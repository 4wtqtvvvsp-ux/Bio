//
//  ClassInfoView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

struct ClassInfoView: View {
    @Environment(\.dismiss) var dismiss
    private let allPacks = Pack.allPacks.sorted(by: { $0.id < $1.id })
    
    // グリッドレイアウト（3列）
    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]
    
    var body: some View {
        ZStack {
            AppColors.base
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ヘッダー
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20))
                            .foregroundColor(AppColors.accent)
                    }
                    
                    Spacer()
                    
                    Text("classについて")
                        .font(.system(size: 24, weight: .bold))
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
                .padding(.bottom, 20)
                
                // class一覧
                ScrollView {
                    VStack(spacing: 0) {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(allPacks) { pack in
                                ClassCardView(pack: pack)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        
                        // 説明テキスト
                        Text("バッタclassの星2つなら19級。星3つなら18級となるように、日本フラッシュ暗算検定協会の基準に合わせて難易度を設定しております。")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(AppColors.accent.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 20)
                    }
                }
            }
        }
    }
}

// classカードビュー
struct ClassCardView: View {
    let pack: Pack
    
    // 動物アイコンのリスト
    private let animalIcons = ["バッタ", "カエル", "ヘビ", "ウサギ", "キツネ", "オオカミ", "ワシ", "クロヒョウ", "ライオン", "ティラノ"]
    
    // 級/段の範囲を取得
    private var levelRange: String {
        let levels = pack.levels.sorted(by: { $0.id > $1.id }) // 高い順にソート
        guard let firstLevel = levels.first, let lastLevel = levels.last else {
            return ""
        }
        
        // 級の場合は「○級〜○級」、段の場合は「○段〜○段」と表示
        if firstLevel.name.contains("級") {
            return "\(firstLevel.name)〜\(lastLevel.name)"
        } else {
            return "\(firstLevel.name)〜\(lastLevel.name)"
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // アイコン
            ZStack {
                Circle()
                    .fill(AppColors.main)
                    .frame(width: 60, height: 60)
                
                // 動物アイコンは画像リソース、それ以外はSF Symbols
                if animalIcons.contains(pack.iconName) {
                    Image(pack.iconName)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: pack.iconName)
                        .font(.system(size: 30, weight: .medium))
                        .foregroundColor(.white)
                }
            }
            
            // class名と級/段範囲
            VStack(spacing: 2) {
                Text(pack.name)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppColors.accent)
                
                Text("class")
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(AppColors.accent.opacity(0.6))
                
                // 級/段範囲
                if !levelRange.isEmpty {
                    Text(levelRange)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(AppColors.accent.opacity(0.8))
                        .padding(.top, 2)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(AppColors.card)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(AppColors.accent.opacity(0.1), lineWidth: 1)
        )
    }
}

#Preview {
    ClassInfoView()
}

