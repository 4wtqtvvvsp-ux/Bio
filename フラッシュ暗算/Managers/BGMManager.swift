//
//  BGMManager.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import Foundation
import AVFoundation

class BGMManager: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared = BGMManager()
    
    private var audioPlayer: AVAudioPlayer?
    private var nextAudioPlayer: AVAudioPlayer? // 次のループ用のプレイヤー
    private var currentPackName: String?
    private var fadeTimer: Timer?
    private var isFirstPlayForCurrentTrack: Bool = false
    private var fadeCurrentStep: Int = 0
    private var loopCheckTimer: Timer?
    private var currentBGMURL: URL?
    private var targetVolume: Double = 0.5
    
    private override init() {
        // バックグラウンドでも再生できるように設定
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
    }
    
    // 現在の階級に応じたBGMを再生
    func playBGMForCurrentRank() {
        // テスト用の階級が設定されている場合はそれを優先
        if let testPackName = UserDefaults.standard.string(forKey: "test_bgm_pack_name"), !testPackName.isEmpty {
            print("🎵 BGM: Using test pack: \(testPackName)")
            playTestBGM(for: testPackName)
            return
        }
        
        // BGMが無効になっている場合は再生しない
        let bgmEnabled = UserDefaults.standard.object(forKey: "bgm_enabled") as? Bool ?? true
        if !bgmEnabled {
            print("🎵 BGM: BGM is disabled, skipping")
            stopBGM()
            return
        }
        
        // ユーザーがクリアした最高難易度のPackを取得
        let highestPack = getHighestClearedPack()
        
        // どの階級もクリアしていない場合はBGMを流さない
        guard let pack = highestPack else {
            print("🎵 BGM: No class cleared yet, stopping BGM")
            stopBGM()
            return
        }
        
        let packName = pack.name
        
        print("🎵 BGM: Attempting to play BGM for pack: \(packName)")
        print("🎵 BGM: Highest cleared pack: \(packName)")
        
        // 既に同じBGMが再生中の場合は何もしない
        if currentPackName == packName && audioPlayer?.isPlaying == true {
            print("🎵 BGM: Already playing \(packName), skipping")
            return
        }
        
        // 音量を設定から読み込む
        let volume = UserDefaults.standard.object(forKey: "bgm_volume") as? Double ?? 0.5
        
        // BGMを再生
        playBGM(for: packName, volume: volume)
    }
    
    // テスト用：指定された階級のBGMを再生
    func playTestBGM(for packName: String) {
        // BGMが無効になっている場合は再生しない
        let bgmEnabled = UserDefaults.standard.object(forKey: "bgm_enabled") as? Bool ?? true
        if !bgmEnabled {
            print("🎵 BGM: BGM is disabled, skipping")
            stopBGM()
            return
        }
        
        print("🎵 BGM: [TEST MODE] Playing BGM for pack: \(packName)")
        
        // 既に同じBGMが再生中の場合は何もしない
        if currentPackName == packName && audioPlayer?.isPlaying == true {
            print("🎵 BGM: Already playing \(packName), skipping")
            return
        }
        
        // 音量を設定から読み込む
        let volume = UserDefaults.standard.object(forKey: "bgm_volume") as? Double ?? 0.5
        
        // BGMを再生
        playBGM(for: packName, volume: volume)
    }
    
    // 指定されたPack名のBGMを再生
    private func playBGM(for packName: String, volume: Double = 0.5) {
        // 既存のタイマーを停止
        fadeTimer?.invalidate()
        fadeTimer = nil
        loopCheckTimer?.invalidate()
        loopCheckTimer = nil
        
        // 新しいBGMファイルを開始する場合は最初の再生として扱う
        let isNewTrack = currentPackName != packName
        
        // 既存のプレイヤーを停止
        audioPlayer?.stop()
        nextAudioPlayer?.stop()
        
        // まず、BGMフォルダ内のファイルを読み込む
        var url = Bundle.main.url(forResource: packName, withExtension: "mp3", subdirectory: "BGM")
        
        // BGMフォルダ内で見つからない場合、ルートディレクトリで試す
        if url == nil {
            print("🎵 BGM: File not found in BGM folder, trying root directory")
            url = Bundle.main.url(forResource: packName, withExtension: "mp3")
        }
        
        // それでも見つからない場合、BGM/フォルダで試す（スラッシュ付き）
        if url == nil {
            print("🎵 BGM: File not found in root, trying BGM/ folder")
            url = Bundle.main.url(forResource: packName, withExtension: "mp3", subdirectory: "BGM/")
        }
        
        guard let fileURL = url else {
            print("❌ BGM: File not found for: \(packName).mp3")
            print("🎵 BGM: Available resources in bundle:")
            if let resourcePath = Bundle.main.resourcePath {
                print("🎵 BGM: Resource path: \(resourcePath)")
            }
            return
        }
        
        print("✅ BGM: Found file at: \(fileURL.path)")
        
        currentBGMURL = fileURL
        targetVolume = volume
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: fileURL)
            audioPlayer?.delegate = self
            audioPlayer?.numberOfLoops = 0 // 手動でループを制御
            
            // 最初の再生時のみフェードインを適用
            if isNewTrack {
                isFirstPlayForCurrentTrack = true
                audioPlayer?.volume = 0.0 // 最初は音量0から開始
                print("🎵 BGM: Starting with fade-in for new track")
            } else {
                isFirstPlayForCurrentTrack = false
                audioPlayer?.volume = Float(volume) // 通常通り音量を設定
            }
            
            if audioPlayer?.play() == true {
                print("✅ BGM: Successfully started playing \(packName) at volume \(isNewTrack ? "0.0 (fading in)" : String(volume))")
                currentPackName = packName
                
                // 最初の再生時のみフェードインを実行
                if isNewTrack {
                    startFadeIn(targetVolume: volume, duration: 2.0) // 2秒でフェードイン
                }
                
                // シームレスループ用のタイマーを開始
                startSeamlessLoopCheck()
            } else {
                print("❌ BGM: Failed to start playing \(packName)")
            }
        } catch {
            print("❌ BGM: Failed to play BGM: \(error.localizedDescription)")
        }
    }
    
    // シームレスループ用のタイマーを開始
    private func startSeamlessLoopCheck() {
        guard let player = audioPlayer, let url = currentBGMURL else { return }
        
        // 曲の長さを取得
        let duration = player.duration
        
        // 曲が終わる0.15秒前に次のループを開始
        let checkInterval = 0.01 // 0.01秒ごとにチェック（より頻繁にチェック）
        let prepareTime = 0.15 // 0.15秒前に準備（曲が終わりきる前に開始）
        
        loopCheckTimer = Timer.scheduledTimer(withTimeInterval: checkInterval, repeats: true) { [weak self] timer in
            guard let self = self, let player = self.audioPlayer else {
                timer.invalidate()
                return
            }
            
            let currentTime = player.currentTime
            let remainingTime = duration - currentTime
            
            // 曲が終わる少し前に次のループを開始
            if remainingTime <= prepareTime && self.nextAudioPlayer == nil {
                // 次のループ用のプレイヤーを準備
                do {
                    self.nextAudioPlayer = try AVAudioPlayer(contentsOf: url)
                    self.nextAudioPlayer?.delegate = self
                    self.nextAudioPlayer?.numberOfLoops = 0
                    self.nextAudioPlayer?.volume = player.volume
                    self.nextAudioPlayer?.currentTime = 0
                    
                    // 準備（prepareToPlay）を呼び出してバッファリング
                    _ = self.nextAudioPlayer?.prepareToPlay()
                    
                    // 次のループを開始（現在のプレイヤーと同時に再生）
                    if self.nextAudioPlayer?.play() == true {
                        print("🎵 BGM: Started next loop seamlessly at \(String(format: "%.2f", remainingTime))s remaining")
                    }
                } catch {
                    print("❌ BGM: Failed to prepare next loop: \(error)")
                }
            }
        }
        
        // RunLoopに追加
        if let timer = loopCheckTimer {
            RunLoop.current.add(timer, forMode: .common)
        }
    }
    
    // AVAudioPlayerDelegate: 曲が終了した時
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        // 終了したプレイヤーが現在のプレイヤーかどうか確認
        if player == audioPlayer {
            // 次のプレイヤーが既に再生中なら、それをメインに切り替え
            if let nextPlayer = nextAudioPlayer, nextPlayer.isPlaying {
                // 古いプレイヤーを停止して削除
                audioPlayer?.stop()
                audioPlayer = nextPlayer
                nextAudioPlayer = nil
                
                // 次のループ用のタイマーを再開
                startSeamlessLoopCheck()
                print("🎵 BGM: Switched to next loop seamlessly")
            } else {
                // 次のプレイヤーが準備できていない場合は即座にループ
                if let url = currentBGMURL {
                    do {
                        let newPlayer = try AVAudioPlayer(contentsOf: url)
                        newPlayer.delegate = self
                        newPlayer.numberOfLoops = 0
                        newPlayer.volume = Float(targetVolume)
                        newPlayer.currentTime = 0
                        _ = newPlayer.prepareToPlay()
                        
                        if newPlayer.play() {
                            audioPlayer = newPlayer
                            startSeamlessLoopCheck()
                            print("🎵 BGM: Looped immediately")
                        }
                    } catch {
                        print("❌ BGM: Failed to loop: \(error)")
                    }
                }
            }
        } else if player == nextAudioPlayer {
            // 次のプレイヤーが終了した場合（通常は発生しないはず）
            nextAudioPlayer = nil
        }
    }
    
    // フェードインを開始
    private func startFadeIn(targetVolume: Double, duration: Double) {
        guard let player = audioPlayer else {
            print("❌ BGM: Cannot start fade-in, audioPlayer is nil")
            return
        }
        
        let startVolume: Float = 0.0
        let endVolume = Float(targetVolume)
        let steps = 60.0 // 60ステップ（約2秒）
        let stepDuration = duration / steps
        let volumeIncrement = (endVolume - startVolume) / Float(steps)
        
        print("🎵 BGM: Starting fade-in from \(startVolume) to \(endVolume) over \(duration) seconds")
        
        // フェードインのステップをリセット
        fadeCurrentStep = 0
        player.volume = startVolume
        
        // メインスレッドでTimerを実行
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.fadeTimer = Timer.scheduledTimer(withTimeInterval: stepDuration, repeats: true) { [weak self] timer in
                guard let self = self, let player = self.audioPlayer else {
                    timer.invalidate()
                    return
                }
                
                self.fadeCurrentStep += 1
                let newVolume = min(startVolume + (volumeIncrement * Float(self.fadeCurrentStep)), endVolume)
                player.volume = newVolume
                
                print("🎵 BGM: Fade-in step \(self.fadeCurrentStep)/\(Int(steps)), volume: \(newVolume)")
                
                if newVolume >= endVolume || self.fadeCurrentStep >= Int(steps) {
                    player.volume = endVolume
                    timer.invalidate()
                    self.fadeTimer = nil
                    self.isFirstPlayForCurrentTrack = false
                    self.fadeCurrentStep = 0
                    print("✅ BGM: Fade-in completed at volume \(endVolume)")
                }
            }
            
            // RunLoopに追加して確実に実行されるようにする
            if let timer = self.fadeTimer {
                RunLoop.current.add(timer, forMode: .common)
            }
        }
    }
    
    // 音量を設定
    func setVolume(_ volume: Double) {
        targetVolume = volume
        audioPlayer?.volume = Float(volume)
        nextAudioPlayer?.volume = Float(volume)
        print("🎵 BGM: Volume set to \(volume)")
    }
    
    // BGMを停止
    func stopBGM() {
        fadeTimer?.invalidate()
        fadeTimer = nil
        loopCheckTimer?.invalidate()
        loopCheckTimer = nil
        audioPlayer?.stop()
        nextAudioPlayer?.stop()
        audioPlayer = nil
        nextAudioPlayer = nil
        currentPackName = nil
        currentBGMURL = nil
        isFirstPlayForCurrentTrack = false
    }
    
    // BGMを一時停止
    func pauseBGM() {
        audioPlayer?.pause()
    }
    
    // BGMを再開
    func resumeBGM() {
        audioPlayer?.play()
    }
    
    // ユーザーがクリアした最高難易度のPackを取得
    private func getHighestClearedPack() -> Pack? {
        // すべてのPackを確認し、少なくとも1つの難易度がクリア済みのPackを探す
        let clearedPacks = Pack.allPacks.filter { pack in
            // このPackの少なくとも1つの難易度がクリア済みかチェック
            pack.levelIds.contains { levelId in
                Level.getProgress(for: levelId) >= 1.0
            }
        }
        
        // IDが最も大きい（難易度が最も高い）Packを返す
        return clearedPacks.max(by: { $0.id < $1.id })
    }
}

