//
//  LessonListView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

struct LessonListView: View {
    @State private var packs = Pack.allPacks
    @State private var streakCount = 1
    @State private var selectedPackId: Int? = nil
    @State private var selectedDifficultyIndex: Int? = nil
    @State private var userLevel: Int = 1
    @State private var refreshTrigger: UUID = UUID()
    @State private var showSettings: Bool = false
    
    // レベルを読み込む
    private func loadUserLevel() {
        let key = "user_level"
        let level = UserDefaults.standard.integer(forKey: key)
        userLevel = level > 0 ? level : 1 // デフォルトは1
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
    
    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            headerView
            
            // パック一覧
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(packs.sorted(by: { $0.id < $1.id })) { pack in
                        PackCardView(
                            pack: pack,
                            selectedPackId: $selectedPackId,
                            selectedDifficultyIndex: $selectedDifficultyIndex,
                            onGameViewDismissed: {
                                // ゲーム画面が閉じられたときにレベルを更新
                                loadUserLevel()
                                // 最高難易度のPackを更新するためにビューを再描画
                                refreshTrigger = UUID()
                                // 階級が変わった可能性があるのでBGMを更新
                                BGMManager.shared.playBGMForCurrentRank()
                            }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(AppColors.base)
        .onAppear {
            // 画面が表示されるたびにレベルを再読み込み
            loadUserLevel()
            // BGMを更新（階級が変わった場合に備えて）
            BGMManager.shared.playBGMForCurrentRank()
        }
        .id(refreshTrigger) // refreshTriggerが変わるとビューが再描画される
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
    
    // ヘッダー
    private var headerView: some View {
        HStack {
            // ユーザーアイコンとレベル
            VStack(spacing: 4) {
                // ユーザーアイコン（最高難易度のclassアイコンを右下に重ねて表示）
                ZStack(alignment: .bottomTrailing) {
                    // メインのユーザーアイコン
                    ZStack {
                        Circle()
                            .fill(AppColors.accent.opacity(0.1))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 24))
                            .foregroundColor(AppColors.accent)
                    }
                    
                    // 最高難易度のclassアイコン（右下に配置）
                    if let highestPack = getHighestClearedPack() {
                        ZStack {
                            Circle()
                                .fill(AppColors.main)
                                .frame(width: 20, height: 20)
                            
                            // 動物アイコンは画像リソース、それ以外はSF Symbols
                            let animalIcons = ["バッタ", "カエル", "ヘビ", "ウサギ", "キツネ", "オオカミ", "ワシ", "クロヒョウ", "ライオン", "ティラノ"]
                            if animalIcons.contains(highestPack.iconName) {
                                Image(highestPack.iconName)
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 12, height: 12)
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: highestPack.iconName)
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.white)
                            }
                        }
                        .offset(x: 2, y: 2)
                    }
                }
                
                // レベル表示
                Text("Lv.\(userLevel)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(AppColors.accent)
            }
            
            Spacer()
            
            // 設定ボタン
            Button(action: {
                showSettings = true
            }) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20))
                    .foregroundColor(AppColors.accent)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppColors.base)
    }
}

// パックカードビュー
struct PackCardView: View {
    let pack: Pack
    @Binding var selectedPackId: Int?
    @Binding var selectedDifficultyIndex: Int?
    let onGameViewDismissed: () -> Void
    @State private var playButtonScale: CGFloat = 1.0
    @State private var showGameView: Bool = false
    
    private var isPackSelected: Bool {
        selectedPackId == pack.id
    }
    
    private var localSelectedDifficultyIndex: Int? {
        isPackSelected ? selectedDifficultyIndex : nil
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 上部：パック情報
            HStack(spacing: 12) {
                // アイコン
                ZStack {
                    Circle()
                        .fill(pack.totalProgress >= 1.0 ? AppColors.main : AppColors.base)
                        .frame(width: 40, height: 40)
                    
                    // 動物アイコンは画像リソース、それ以外はSF Symbols
                    let animalIcons = ["バッタ", "カエル", "ヘビ", "ウサギ", "キツネ", "オオカミ", "ワシ", "クロヒョウ", "ライオン", "ティラノ"]
                    if animalIcons.contains(pack.iconName) {
                        Image(pack.iconName)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundColor(pack.totalProgress >= 1.0 ? .white : AppColors.accent)
                    } else {
                        Image(systemName: pack.iconName)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(pack.totalProgress >= 1.0 ? .white : AppColors.accent)
                    }
                }
                
                // パック情報
                VStack(alignment: .leading, spacing: 6) {
                    // パック名とプレイボタン
                    HStack(alignment: .top) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(pack.name)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(AppColors.accent)
                            
                            Text("class")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundColor(AppColors.accent.opacity(0.4))
                        }
                        
                        Spacer()
                        
                        // プレイボタン
                        Button(action: {
                            // ティラノclassの場合はdifficultyIndexを0固定
                            let difficultyIndex = pack.name == "ティラノ" ? 0 : localSelectedDifficultyIndex
                            
                            if let difficultyIndex = difficultyIndex {
                                // アニメーション
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                    playButtonScale = 0.85
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                        playButtonScale = 1.0
                                    }
                                    
                                    // ゲーム画面を表示
                                    if GameSettings.getSettings(packName: pack.name, difficultyIndex: difficultyIndex) != nil {
                                        showGameView = true
                                    }
                                }
                            }
                        }) {
                            ZStack {
                                let isTyranno = pack.name == "ティラノ"
                                let isEnabled = isTyranno || localSelectedDifficultyIndex != nil
                                
                                Circle()
                                    .fill(isEnabled ? AppColors.main : AppColors.base)
                                    .frame(width: 36, height: 36)
                                
                                Image(systemName: "play.fill")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(isEnabled ? .white : AppColors.accent.opacity(0.5))
                            }
                            .scaleEffect(playButtonScale)
                        }
                        .disabled(pack.name != "ティラノ" && localSelectedDifficultyIndex == nil)
                    }
                    
                    // レベル範囲情報
                    let levelRange = getLevelRange(pack: pack)
                    Text(levelRange)
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.accent.opacity(0.6))
                }
                
                Spacer()
            }
            
            // 下部：5つのボタン（ティラノclassの場合は非表示）
            if pack.name != "ティラノ" {
                HStack(spacing: 8) {
                    DifficultyButton(
                        title: "Beginner",
                        pack: pack,
                        difficultyIndex: 0,
                        selectedPackId: $selectedPackId,
                        selectedDifficultyIndex: $selectedDifficultyIndex
                    )
                    DifficultyButton(
                        title: "Learner",
                        pack: pack,
                        difficultyIndex: 1,
                        selectedPackId: $selectedPackId,
                        selectedDifficultyIndex: $selectedDifficultyIndex
                    )
                    DifficultyButton(
                        title: "Riser",
                        pack: pack,
                        difficultyIndex: 2,
                        selectedPackId: $selectedPackId,
                        selectedDifficultyIndex: $selectedDifficultyIndex
                    )
                    DifficultyButton(
                        title: "Master",
                        pack: pack,
                        difficultyIndex: 3,
                        selectedPackId: $selectedPackId,
                        selectedDifficultyIndex: $selectedDifficultyIndex
                    )
                    DifficultyButton(
                        title: "Legend",
                        pack: pack,
                        difficultyIndex: 4,
                        selectedPackId: $selectedPackId,
                        selectedDifficultyIndex: $selectedDifficultyIndex
                    )
                }
            }
        }
        .padding(16)
        .background(AppColors.card)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.accent.opacity(0.1), lineWidth: 1)
        )
        .fullScreenCover(isPresented: $showGameView, onDismiss: {
            // ゲーム画面が閉じられたときにレベルを更新
            onGameViewDismissed()
        }) {
            // ティラノclassの場合はdifficultyIndexを0固定
            let difficultyIndex = pack.name == "ティラノ" ? 0 : localSelectedDifficultyIndex
            if let difficultyIndex = difficultyIndex,
               let settings = GameSettings.getSettings(packName: pack.name, difficultyIndex: difficultyIndex) {
                FlashCalculationView(settings: settings)
            }
        }
    }
    
    private func getLevelRange(pack: Pack) -> String {
        let sortedLevels = pack.levels.sorted(by: { $0.id > $1.id })
        guard let first = sortedLevels.first, let last = sortedLevels.last else {
            return ""
        }
        return "\(first.name) 〜 \(last.name)"
    }
}

// 難易度ボタン
struct DifficultyButton: View {
    let title: String
    let pack: Pack
    let difficultyIndex: Int
    @Binding var selectedPackId: Int?
    @Binding var selectedDifficultyIndex: Int?
    
    // 各難易度の星の数（後で変更可能）
    private var starCount: Int {
        switch title {
        case "Beginner": return 1
        case "Learner": return 2
        case "Riser": return 3
        case "Master": return 4
        case "Legend": return 5
        default: return 0
        }
    }
    
    // 対応するLevelが完了しているかどうか
    private var isCompleted: Bool {
        guard difficultyIndex >= 0 && difficultyIndex < pack.levelIds.count else {
            return false
        }
        let levelId = pack.levelIds[difficultyIndex]
        // UserDefaultsから進捗を読み込んで判定
        let progress = Level.getProgress(for: levelId)
        return progress >= 1.0
    }
    
    private var isSelected: Bool {
        selectedPackId == pack.id && selectedDifficultyIndex == difficultyIndex
    }
    
    var body: some View {
        Button(action: {
            // 難易度選択の処理
            if selectedPackId == pack.id && selectedDifficultyIndex == difficultyIndex {
                // 同じボタンを再度タップすると選択解除
                selectedPackId = nil
                selectedDifficultyIndex = nil
            } else {
                // 新しい難易度を選択（前の選択は自動的に解除される）
                selectedPackId = pack.id
                selectedDifficultyIndex = difficultyIndex
            }
        }) {
            // 星またはチェックマークの表示
            HStack(spacing: 0) {
                ForEach(0..<starCount, id: \.self) { _ in
                    Image(systemName: isCompleted ? "checkmark" : "star.fill")
                        .font(.system(size: 10))
                        .foregroundColor(isSelected ? .white : AppColors.main)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? AppColors.main : AppColors.base)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? AppColors.main : Color.clear, lineWidth: 2)
            )
        }
    }
}

#Preview {
    LessonListView()
}

