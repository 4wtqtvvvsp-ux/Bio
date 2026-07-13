//
//  QuestionPreviewView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

struct QuestionPreviewView: View {
    let questionCount: Int
    let currentQuestionIndex: Int  // 現在の問題番号（1問目なら1、2問目なら2...）
    let questionResults: [Bool]  // 過去の問題の結果（正解: true, 不正解: false）
    let onStart: () -> Void
    
    // 前の問題の結果（最新の結果）
    private var previousResult: Bool? {
        guard !questionResults.isEmpty else { return nil }
        return questionResults.last
    }
    
    // 現在の連続正解数（ストリーク数）
    private var currentStreak: Int {
        var streak = 0
        for result in questionResults.reversed() {
            if result {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }
    
    // ストリークが続いているかどうか（3問以上）
    private var isInStreak: Bool {
        return currentStreak >= 3
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // 問題数表示または前の問題の結果表示
            VStack(spacing: 6) {
                Spacer()
                    .frame(height: 10) // 上部の余白を小さく
                if let result = previousResult {
                    if result && isInStreak {
                        // ストリークが続いている時：炎アイコン、大きな数字、Streakテキストを表示
                        Image("炎")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(AppColors.main)
                            .frame(width: 100, height: 100)
                        
                        Text("\(currentStreak)")
                            .font(.system(size: 80, weight: .bold))
                            .foregroundColor(AppColors.accent)
                        
                        Text("Streak")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(AppColors.accent)
                    } else {
                        // ストリークが続いていない時：通常の結果表示
                        Image(systemName: result ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(result ? AppColors.main : AppColors.accent)
                        
                        Text(result ? "正解！" : "不正解")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(AppColors.accent)
                    }
                } else {
                    // 最初の問題の時は「10問連続チャレンジ」を表示
                    Text("\(questionCount)")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(AppColors.accent)
                    
                    Text("問連続チャレンジ")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(AppColors.accent)
                }
            }
            
            // 問題番号をグリッドレイアウトで表示（縦2行×横5列）
            let columns = [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10)
            ]
            
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(1...questionCount, id: \.self) { index in
                    let isCompleted = index < currentQuestionIndex
                    let isCorrect = isCompleted && index - 1 < questionResults.count ? questionResults[index - 1] : nil
                    QuestionNumberView(
                        number: index,
                        isCurrent: index == currentQuestionIndex,
                        isCompleted: isCompleted,
                        isCorrect: isCorrect
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 30)
            
            Spacer()
            
            // 開始ボタン
            Button(action: {
                onStart()
            }) {
                Text("開始")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 200, height: 50)
                    .background(AppColors.main)
                    .cornerRadius(25)
            }
            .padding(.bottom, 20)
        }
    }
}

// 問題番号ビュー
struct QuestionNumberView: View {
    let number: Int
    let isCurrent: Bool  // 現在の問題かどうか
    let isCompleted: Bool  // 完了した問題かどうか
    let isCorrect: Bool?  // 正解かどうか（nilの場合は未完了）
    
    var body: some View {
        ZStack {
            // 外側の円（パス）
            Circle()
                .fill(AppColors.card)
                .frame(width: 40, height: 40)
                .shadow(color: AppColors.accent.opacity(0.2), radius: 2, x: 0, y: 1)
            
            // 内側の円
            Circle()
                .fill(circleColor)
                .frame(width: 32, height: 32)
            
            // 表示内容
            if isCompleted, let correct = isCorrect {
                // 完了した問題：丸またはバツ
                Image(systemName: correct ? "checkmark" : "xmark")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            } else if isCurrent {
                // 現在の問題：数字（メインカラー背景、白文字）
                Text("\(number)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            } else {
                // 未完了の問題：数字（ベースカラー背景、アクセントカラー文字）
                Text("\(number)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(AppColors.accent)
            }
        }
    }
    
    private var circleColor: Color {
        if isCurrent {
            return AppColors.main
        } else if isCompleted, let correct = isCorrect {
            return correct ? AppColors.main : AppColors.accent
        } else {
            return AppColors.base
        }
    }
}

#Preview {
    QuestionPreviewView(questionCount: 10, currentQuestionIndex: 3, questionResults: [true, false], onStart: {})
}

