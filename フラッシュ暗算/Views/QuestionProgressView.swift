//
//  QuestionProgressView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

struct QuestionProgressView: View {
    let currentQuestionIndex: Int // 0-based index
    let questionResults: [Bool] // これまでの問題の結果
    
    // 連続正解の範囲を計算（3問以上連続正解している範囲）
    private var hotStreakRanges: [(start: Int, end: Int)] {
        var ranges: [(start: Int, end: Int)] = []
        var streakStart: Int? = nil
        var streakCount = 0
        
        for (index, isCorrect) in questionResults.enumerated() {
            if isCorrect {
                if streakStart == nil {
                    streakStart = index
                }
                streakCount += 1
            } else {
                if let start = streakStart, streakCount >= 3 {
                    ranges.append((start: start, end: index - 1))
                }
                streakStart = nil
                streakCount = 0
            }
        }
        
        // 最後まで連続正解している場合
        if let start = streakStart, streakCount >= 3 {
            ranges.append((start: start, end: questionResults.count - 1))
        }
        
        return ranges
    }
    
    // 指定された問題番号がホットストリークの範囲内かどうか
    private func isInHotStreak(questionNumber: Int) -> Bool {
        let index = questionNumber - 1
        return hotStreakRanges.contains { range in
            index >= range.start && index <= range.end
        }
    }
    
    // 指定された問題番号がホットストリークの最後かどうか
    private func isLastInHotStreak(questionNumber: Int) -> Bool {
        let index = questionNumber - 1
        return hotStreakRanges.contains { range in
            range.end == index
        }
    }
    
    // 指定された問題番号の後にホットストリークが続くかどうか（バーを繋ぐため）
    private func hasNextInHotStreak(questionNumber: Int) -> Bool {
        let index = questionNumber - 1
        return hotStreakRanges.contains { range in
            index >= range.start && index < range.end
        }
    }
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            // ホットストリークのバー（1本の長いバーでストリーク全体を繋ぐ）と炎アイコン
            ForEach(hotStreakRanges, id: \.start) { range in
                let startQuestion = range.start + 1
                let endQuestion = range.end + 1
                let barWidth = CGFloat(endQuestion - startQuestion) * 28.0 // カードの幅 × カード数
                let startX = CGFloat(startQuestion - 1) * 28.0 + 14.0 // 最初のカードの右端
                let lastCardCenterX = 12.0 + CGFloat(endQuestion - 1) * 28.0 + 14.0 // 最後のカードの中心X位置
                
                // バー
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(AppColors.main) // 緑色
                    .frame(width: barWidth, height: 3)
                    .offset(x: 12 + startX, y: 10) // padding(12) + 開始位置、カードの上部（アイコンの位置）を少し下げる
                    .zIndex(1) // カードより前に表示
                
                // 炎アイコン（最後のカードの左上に配置）
                Image("炎")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(AppColors.main) // 緑色
                    .frame(width: 14, height: 14)
                    .offset(x: lastCardCenterX - 6, y: 4) // 最後のカードの中心から左に6、上に4移動（さらに上げる）
                    .zIndex(2) // 最前面に表示
            }
            
            // カード
            HStack(spacing: 0) {
                ForEach(1...10, id: \.self) { questionNumber in
                    QuestionStatusCard(
                        questionNumber: questionNumber,
                        isCurrent: questionNumber == currentQuestionIndex + 1,
                        isCompleted: questionNumber <= questionResults.count,
                        isCorrect: questionNumber <= questionResults.count ? questionResults[questionNumber - 1] : nil,
                        isInHotStreak: isInHotStreak(questionNumber: questionNumber),
                        isLastInHotStreak: isLastInHotStreak(questionNumber: questionNumber)
                    )
                    .zIndex(0) // カードはバーの後ろ
                }
            }
            .padding(.horizontal, 12)
        }
    }
}

struct QuestionStatusCard: View {
    let questionNumber: Int
    let isCurrent: Bool
    let isCompleted: Bool
    let isCorrect: Bool? // nil if not completed, true if correct, false if incorrect
    let isInHotStreak: Bool // ホットストリークの範囲内かどうか
    let isLastInHotStreak: Bool // ホットストリークの最後かどうか
    
    var body: some View {
        ZStack {
            // カード背景
            RoundedRectangle(cornerRadius: 6)
                .fill(backgroundColor)
                .frame(width: 28, height: 36)
            
            VStack(spacing: 2) {
                // アイコン部分
                ZStack {
                    if isCurrent {
                        // 現在の問題：アイコンなし（背景色のみで識別）
                        EmptyView()
                    } else if isCompleted {
                        // 完了した問題：ストリーク中はアイコンを表示しない、それ以外はチェックマークまたはバツマーク
                        if !isInHotStreak {
                            Circle()
                                .fill(iconBackgroundColor)
                                .frame(width: 16, height: 16)
                            
                            Image(systemName: isCorrect == true ? "checkmark" : "xmark")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                        }
                    } else {
                        // まだの問題：グレーの円
                        Circle()
                            .fill(AppColors.base)
                            .frame(width: 16, height: 16)
                    }
                }
                .frame(height: 16)
                
                // 問題番号
                Text("\(questionNumber)")
                    .font(.system(size: 9, weight: isCurrent ? .bold : .regular))
                    .foregroundColor(textColor)
            }
        }
    }
    
    private var backgroundColor: Color {
        if isCurrent {
            return AppColors.card
        } else {
            return AppColors.base
        }
    }
    
    private var iconBackgroundColor: Color {
        if isCorrect == true {
            return AppColors.main
        } else {
            return AppColors.accent
        }
    }
    
    private var textColor: Color {
        if isCurrent {
            return AppColors.accent
        } else {
            return AppColors.accent.opacity(0.6)
        }
    }
}

#Preview {
    VStack {
        QuestionProgressView(currentQuestionIndex: 5, questionResults: [true, true, true, true, false])
            .padding()
    }
    .background(AppColors.base)
}

