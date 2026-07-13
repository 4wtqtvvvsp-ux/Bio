//
//  ResultView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

struct ResultView: View {
    let correctCount: Int
    let maxStreak: Int
    let isCleared: Bool
    let packName: String
    let difficultyIndex: Int
    let wasAlreadyClearedBefore: Bool
    let onRestart: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var currentXP: Double = 0.0
    @State private var gainedXP: Int = 0
    @State private var userLevel: Int = 1
    @State private var showContinue: Bool = false
    @State private var streakMultiplier: Double = 1.0
    @State private var basePoints: Int = 0
    @State private var animatedXP: Double = 0.0
    @State private var animatedLevel: Int = 1
    @State private var initialLevel: Int = 1
    
    // レベルアップしたかどうかを動的に判定（アニメーション中も終了後も一貫）
    private var didLevelUp: Bool {
        animatedLevel > initialLevel
    }
    
    // class別のクリアポイント
    private func getClearPoints(for packName: String) -> Int {
        switch packName {
        case "バッタ": return 50
        case "カエル": return 150
        case "ヘビ": return 250
        case "ウサギ": return 300
        case "キツネ": return 350
        case "オオカミ": return 400
        case "ワシ": return 450
        case "クロヒョウ": return 500
        case "ライオン": return 550
        case "ティラノ": return 5000
        default: return 0
        }
    }
    
    // 正解率別のポイント（クリアしていない場合）
    private func getPointsByCorrectCount(_ count: Int) -> Int {
        switch count {
        case 1...3: return 5
        case 4...7: return 10
        case 8...9: return 15
        default: return 0
        }
    }
    
    // ストリーク倍率を計算
    private func getStreakMultiplier(_ streak: Int) -> Double {
        if streak == 10 {
            return 3.0
        } else if streak >= 5 && streak <= 6 {
            return 2.0
        } else if streak >= 3 && streak <= 4 {
            return 1.5
        }
        return 1.0
    }
    
    // 現在の難易度がクリア済みかどうかをチェック（今回クリアした場合は除く）
    private var isAlreadyCleared: Bool {
        // 保存前の状態を使用（今回クリアした場合は除く）
        // 今回クリアした場合は、保存前は未クリアだったはずなので、ポイントを付与する
        if isCleared {
            // 保存前の状態が既にクリア済みだった場合は、ポイントを付与しない
            return wasAlreadyClearedBefore
        }
        
        // 今回クリアしていない場合、現在の進捗をチェック
        guard let pack = Pack.allPacks.first(where: { $0.name == packName }),
              difficultyIndex >= 0 && difficultyIndex < pack.levelIds.count else {
            return false
        }
        let levelId = pack.levelIds[difficultyIndex]
        let progress = Level.getProgress(for: levelId)
        return progress >= 1.0
    }
    
    // XPを計算
    private func calculateXP() -> (base: Int, total: Int, multiplier: Double) {
        // 既にクリア済みの難易度の場合は0ポイント
        if isAlreadyCleared {
            return (0, 0, 1.0)
        }
        
        // ベースポイントを計算
        let base: Int
        if isCleared {
            base = getClearPoints(for: packName)
        } else {
            base = getPointsByCorrectCount(correctCount)
        }
        
        // ストリーク倍率を計算
        let multiplier = getStreakMultiplier(maxStreak)
        
        // 合計ポイントを計算
        let total = Int(Double(base) * multiplier)
        
        return (base, total, multiplier)
    }
    
    var body: some View {
        ZStack {
            AppColors.base
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ヘッダー（固定位置）
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20))
                            .foregroundColor(AppColors.accent)
                    }
                    
                    Spacer()
                    
                    Text("\(packName) class")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppColors.accent)
                    
                    Spacer()
                    
                    // レイアウト調整用の透明なボタン
                    Button(action: {}) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20))
                            .foregroundColor(.clear)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 30)
                .frame(height: 50)
                
                // レベルアップした時のみ、上部に余分なスペースを追加してUI全体を下に押し下げる
                if didLevelUp {
                    Spacer()
                        .frame(height: 30)
                }
                
                Spacer()
                
                // 上部：レベル表示（ダイヤモンド風）
                ZStack {
                    // ダイヤモンド風の背景（回転）
                    RoundedRectangle(cornerRadius: 20)
                        .fill(AppColors.main)
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(45))
                    
                    // レベル数字（正しい向き）
                    Text("\(animatedLevel)")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, 40)
                
                // LEVEL UPテキスト（レベルアップした場合のみ表示）
                if didLevelUp {
                    Text("LEVEL UP")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(AppColors.accent)
                        .padding(.top, 20)
                }
                
                Spacer()
                
                // XPバーセクション
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        // 左側：XPアイコン
                        ZStack {
                            Circle()
                                .fill(AppColors.main)
                                .frame(width: 40, height: 40)
                            
                            Text("XP")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        // 進捗バー
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                // 背景バー
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(AppColors.card)
                                    .frame(height: 20)
                                
                                // 進捗バー（0〜100）- アニメーション用
                                let progress = min(animatedXP / 100.0, 1.0)
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(AppColors.main)
                                    .frame(width: geometry.size.width * progress, height: 20)
                            }
                        }
                        .frame(height: 20)
                        
                        // 右側：次のレベル
                        ZStack {
                            Circle()
                                .fill(AppColors.main)
                                .frame(width: 40, height: 40)
                            
                            Text("\(animatedLevel + 1)")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // XP情報
                    HStack {
                        // 獲得XP
                        Text("+\(gainedXP)")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.accent)
                        
                        Spacer()
                        
                        // 現在XP/必要XP（0〜100）- アニメーション用
                        Text("\(Int(animatedXP))/100")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.accent)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 20)
                
                // BONUSセクション（0ポイントの場合は非表示）
                if gainedXP > 0 {
                    VStack(spacing: 12) {
                        Text("Bonus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(AppColors.accent)
                            .padding(.top, 20)
                        
                        HStack(spacing: 12) {
                            // ベースポイント
                            BonusButton(text: "\(basePoints)p")
                            
                            // ストリークボーナス
                            if maxStreak >= 3 {
                                let multiplierText = streakMultiplier == 3.0 ? "3倍" : streakMultiplier == 2.0 ? "2倍" : "1.5倍"
                                let streakText = maxStreak == 10 ? "全問正解" : "\(maxStreak)連続"
                                BonusButton(text: "\(streakText) \(multiplierText)")
                            }
                            
                            // クリアボーナス
                            if isCleared {
                                BonusButton(text: "クリア")
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                
                Spacer(minLength: 40)
                
                // Continueボタン
                if showContinue {
                    Button(action: {
                        // 同じ難易度で再開
                        onRestart()
                    }) {
                        Text("Continue")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppColors.main)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, didLevelUp ? 10 : 80)
                }
            }
        }
        .onAppear {
            // 現在のレベルとXPを読み込む（プレイ前の状態）
            let levelKey = "user_level"
            let startLevel = UserDefaults.standard.integer(forKey: levelKey)
            let startInitialLevel = startLevel > 0 ? startLevel : 1
            
            let xpKey = "user_xp"
            let startXP = UserDefaults.standard.double(forKey: xpKey)
            
            // XPを計算
            let xpResult = calculateXP()
            basePoints = xpResult.base
            gainedXP = xpResult.total
            streakMultiplier = xpResult.multiplier
            
            // 最終的なXPとレベルを計算（保存は後で）
            var finalXP = startXP + Double(gainedXP)
            var finalLevel = startInitialLevel
            
            // レベルアップ判定（100を超えたらレベルアップ）
            while finalXP >= 100.0 {
                finalXP -= 100.0
                finalLevel += 1
            }
            
            // アニメーション用の初期値を設定
            initialLevel = startInitialLevel
            animatedXP = startXP
            animatedLevel = startInitialLevel
            
            // アニメーションを実行
            animateXPProgress(startXP: startXP, finalXP: finalXP, startLevel: startInitialLevel, finalLevel: finalLevel) {
                // アニメーション完了後に保存
                userLevel = finalLevel
                currentXP = finalXP
                UserDefaults.standard.set(finalLevel, forKey: levelKey)
                UserDefaults.standard.set(finalXP, forKey: xpKey)
                
                // 階級が変わった可能性があるのでBGMを更新
                BGMManager.shared.playBGMForCurrentRank()
                
                // Continueボタンを表示
                showContinue = true
            }
        }
    }
    
    // XPアニメーションを実行（再帰的に処理）
    private func animateXPProgress(startXP: Double, finalXP: Double, startLevel: Int, finalLevel: Int, completion: @escaping () -> Void) {
        animateLevelUp(currentXP: startXP, targetXP: finalXP, currentLevel: startLevel, targetLevel: finalLevel, completion: completion)
    }
    
    // レベルアップアニメーション（再帰的）
    private func animateLevelUp(currentXP: Double, targetXP: Double, currentLevel: Int, targetLevel: Int, completion: @escaping () -> Void) {
        if currentLevel < targetLevel {
            // レベルアップが必要な場合
            // 第1段階：現在のXPから100まで
            withAnimation(.easeOut(duration: 1.0)) {
                animatedXP = 100.0
            }
            
            // 第2段階：レベルアップとリセット
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    self.animatedLevel = currentLevel + 1
                    self.animatedXP = 0.0
                }
                
                // 第3段階：次のレベルアップまたは最終XPまで
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    if currentLevel + 1 < targetLevel {
                        // さらにレベルアップが必要
                        self.animateLevelUp(currentXP: 0.0, targetXP: targetXP, currentLevel: currentLevel + 1, targetLevel: targetLevel, completion: completion)
                    } else {
                        // 最後のレベルアップ、最終XPまでアニメーション
                        withAnimation(.easeOut(duration: 0.8)) {
                            self.animatedXP = targetXP
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            completion()
                        }
                    }
                }
            }
        } else {
            // レベルアップ不要、直接XPをアニメーション
            withAnimation(.easeOut(duration: 1.5)) {
                animatedXP = targetXP
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) {
                completion()
            }
        }
    }
}

// ボーナスボタン
struct BonusButton: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundColor(AppColors.accent)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(AppColors.card)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(AppColors.accent.opacity(0.2), lineWidth: 1)
            )
    }
}

#Preview {
    ResultView(correctCount: 7, maxStreak: 5, isCleared: true, packName: "バッタ", difficultyIndex: 0, wasAlreadyClearedBefore: false, onRestart: {})
}


