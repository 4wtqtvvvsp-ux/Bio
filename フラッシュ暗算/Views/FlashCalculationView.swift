//
//  FlashCalculationView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

struct FlashCalculationView: View {
    let settings: GameSettings
    @Environment(\.dismiss) var dismiss
    @State private var currentNumber: Int = 0
    @State private var currentIndex: Int = 0
    @State private var numbers: [Int] = []
    @State private var isPlaying: Bool = false
    @State private var timer: Timer?
    @State private var startTime: Date?
    @State private var showAnswerInput: Bool = false
    @State private var inputValue: String = ""
    @State private var showResult: Bool = false
    @State private var isCorrect: Bool = false
    @State private var showQuestionPreview: Bool = true
    @State private var currentQuestionIndex: Int = 0
    @State private var questionResults: [Bool] = []
    @State private var allQuestions: [[Int]] = []
    
    // 正解を計算
    private var correctAnswer: Int {
        numbers.reduce(0, +)
    }
    
    // 10問の正答率
    private var correctRate: Double {
        guard !questionResults.isEmpty else { return 0.0 }
        let correctCount = questionResults.filter { $0 }.count
        return Double(correctCount) / Double(questionResults.count)
    }
    
    // 正解数
    private var correctCount: Int {
        questionResults.filter { $0 }.count
    }
    
    // 最大ストリーク数（連続で最大何問正解できたか）
    private var maxStreak: Int {
        var maxStreakCount = 0
        var currentStreak = 0
        
        for result in questionResults {
            if result {
                currentStreak += 1
                maxStreakCount = max(maxStreakCount, currentStreak)
            } else {
                currentStreak = 0
            }
        }
        
        return maxStreakCount
    }
    
    // 現在ストリーク中かどうか（3問以上連続正解）
    private var isInStreak: Bool {
        guard !questionResults.isEmpty else { return false }
        guard questionResults.last == true else { return false }
        
        var streak = 0
        for result in questionResults.reversed() {
            if result {
                streak += 1
            } else {
                break
            }
        }
        
        return streak >= 3
    }
    
    var body: some View {
        ZStack {
            AppColors.base
                .ignoresSafeArea()
            
            VStack(spacing: showAnswerInput ? 20 : 40) {
                // ヘッダー（結果画面では非表示、ResultView内で表示）
                if !(showResult && questionResults.count == 10) {
                    HStack {
                        Button(action: {
                            stopGame()
                            dismiss()
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 20))
                                .foregroundColor(AppColors.accent)
                        }
                        
                        Spacer()
                        
                        // 問題進捗表示（問題を解いている間のみ表示）
                        if !showQuestionPreview && (isPlaying || showAnswerInput || (showResult && questionResults.count < 10)) {
                            QuestionProgressView(
                                currentQuestionIndex: currentQuestionIndex,
                                questionResults: questionResults
                            )
                        } else {
                            // プレースホルダー（レイアウト調整用）
                            Text("\(settings.packName) class")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(AppColors.accent)
                        }
                        
                        Spacer()
                        
                        // プレースホルダー（レイアウト調整用）
                        Image(systemName: "xmark")
                            .font(.system(size: 20))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, showAnswerInput ? 60 : (showQuestionPreview ? (isInStreak ? 90 : 20) : 10))
                }
                
                // 問題準備画面
                if showQuestionPreview {
                    Spacer()
                    QuestionPreviewView(
                        questionCount: 10,
                        currentQuestionIndex: currentQuestionIndex + 1, // 次の問題番号（1問目なら1、2問目なら2...）
                        questionResults: questionResults, // 過去の問題の結果
                        onStart: {
                            if currentQuestionIndex == 0 {
                                prepareQuestions()
                            }
                            showQuestionPreview = false
                            startGame()
                        }
                    )
                    Spacer()
                } else if isPlaying && currentNumber > 0 {
                    Spacer()
                    // アニメーションを無効にするclassのリスト
                    let noAnimationPacks = ["オオカミ", "ワシ", "クロヒョウ", "ライオン", "ティラノ"]
                    let shouldAnimate = !noAnimationPacks.contains(settings.packName)
                    
                    Text("\(currentNumber)")
                        .font(.system(size: 120, weight: .bold))
                        .foregroundColor(AppColors.accent)
                        .id("\(currentNumber)-\(currentIndex)") // 数字とインデックスの組み合わせで一意のID
                        .transition(shouldAnimate ? .opacity.combined(with: .scale) : .identity)
                    Spacer()
                } else if showResult {
                    // 10問終了後の最終結果（成績発表画面）のみ表示
                    if questionResults.count == 10 {
                        ResultView(
                            correctCount: correctCount,
                            maxStreak: maxStreak,
                            isCleared: correctRate >= 0.7,
                            packName: settings.packName,
                            difficultyIndex: settings.difficultyIndex,
                            wasAlreadyClearedBefore: wasAlreadyClearedBefore,
                            onRestart: {
                                // 同じ難易度で再開
                                restartGame()
                            }
                        )
                    }
                } else if showAnswerInput {
                    // 答え入力画面
                    VStack(spacing: 20) {
                        // 上部の余白（進捗カードが見えるように適度な余白）
                        Spacer(minLength: 20)
                        
                        Text("答えを入力")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(AppColors.accent)
                        
                        // 入力値表示
                        Text(inputValue.isEmpty ? "0" : inputValue)
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(AppColors.accent)
                            .frame(minHeight: 80)
                        
                        // テンキー
                        TenKeyView(inputValue: $inputValue, onConfirm: {
                            checkAnswer()
                        })
                        .padding(.top, 30)
                        
                        Spacer(minLength: 20)
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .onDisappear {
            stopGame()
        }
    }
    
    private func prepareQuestions() {
        // 桁数に応じた数字を生成するヘルパー関数
        func generateRandomNumber(digits: Int) -> Int {
            switch digits {
            case 1:
                // 1桁：1〜9
                return Int.random(in: 1...9)
            case 2:
                // 2桁：10の位は1〜9、1の位は0〜9（10〜99）
                let tens = Int.random(in: 1...9)
                let ones = Int.random(in: 0...9)
                return tens * 10 + ones
            case 3:
                // 3桁：100の位は1〜9、10の位は0〜9、1の位は0〜9（100〜999）
                let hundreds = Int.random(in: 1...9)
                let tens = Int.random(in: 0...9)
                let ones = Int.random(in: 0...9)
                return hundreds * 100 + tens * 10 + ones
            default:
                // デフォルトは1桁
                return Int.random(in: 1...9)
            }
        }
        
        // 10問分の問題を生成
        allQuestions = (0..<10).map { _ in
            (0..<settings.count).map { _ in
                generateRandomNumber(digits: settings.digits)
            }
        }
        questionResults = []
        currentQuestionIndex = 0
    }
    
    private func startGame() {
        // 現在の問題の数字を設定
        guard currentQuestionIndex < allQuestions.count else {
            // 10問終了
            showFinalResult()
            return
        }
        
        numbers = allQuestions[currentQuestionIndex]
        currentIndex = 0
        inputValue = ""
        
        // 前の問題の最後の数字が表示されないように、currentNumberをリセット
        currentNumber = 0
        
        // すぐにゲームを開始（isPlayingを先に設定して「準備」と「開始」ボタンが表示されないようにする）
        isPlaying = true
        startTime = Date()
        
        // 少し待ってから最初の数字を表示（前の問題の数字が表示されないように）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.showNextNumber()
        }
    }
    
    private func showNextNumber() {
        guard currentIndex < numbers.count else {
            stopGame()
            return
        }
        
        let nextNumber = numbers[currentIndex]
        
        // アニメーションを無効にするclassのリスト
        let noAnimationPacks = ["オオカミ", "ワシ", "クロヒョウ", "ライオン", "ティラノ"]
        let shouldAnimate = !noAnimationPacks.contains(settings.packName)
        
        if shouldAnimate {
            // 同じ数字が連続する場合でもアニメーションを確実に発生させるため、
            // 一時的に-1（表示されない値）に変更してから実際の数字に戻す
            if currentNumber == nextNumber {
                // 同じ数字の場合、一時的に-1に変更（表示されない）
                // isPlayingがtrueの間は「終了」が表示されないので、-1にしても問題ない
                withAnimation(.easeOut(duration: 0.025)) {
                    currentNumber = -1
                }
                // すぐに実際の数字に戻す
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.025) {
                    withAnimation(.easeIn(duration: 0.075)) {
                        self.currentNumber = nextNumber
                    }
                }
            } else {
                // 異なる数字の場合、直接更新
                withAnimation(.easeInOut(duration: 0.075)) {
                    currentNumber = nextNumber
                }
            }
        } else {
            // アニメーションなしで直接更新
            currentNumber = nextNumber
        }
        
        // 次の数字に進む
        DispatchQueue.main.asyncAfter(deadline: .now() + settings.timePerNumber) {
            currentIndex += 1
            if currentIndex < numbers.count {
                showNextNumber()
            } else {
                stopGame()
            }
        }
    }
    
    private func stopGame() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
        
        // ゲーム終了後、答え入力画面を表示
        if currentIndex >= numbers.count && !numbers.isEmpty {
            showAnswerInput = true
        }
    }
    
    private func checkAnswer() {
        let userAnswer = Int(inputValue) ?? 0
        isCorrect = userAnswer == correctAnswer
        questionResults.append(isCorrect)
        showAnswerInput = false
        
        // 直接問題準備画面を表示（1問ごとの結果画面は表示しない）
        if currentQuestionIndex < 9 {
            currentQuestionIndex += 1
            showQuestionPreview = true
        } else {
            // 10問終了
            showFinalResult()
        }
    }
    
    @State private var wasAlreadyClearedBefore: Bool = false
    
    private func showFinalResult() {
        // 10問終了後の最終結果表示
        isPlaying = false
        showAnswerInput = false
        showResult = true
        // 正答率70%以上でクリア
        isCorrect = correctRate >= 0.7
        
        // 保存前の状態を確認（ResultViewで使用するため）
        if isCorrect {
            // Packから対応するLevel IDを取得
            if let pack = Pack.allPacks.first(where: { $0.name == settings.packName }),
               settings.difficultyIndex >= 0 && settings.difficultyIndex < pack.levelIds.count {
                let levelId = pack.levelIds[settings.difficultyIndex]
                // 保存前の進捗を確認
                let previousProgress = Level.getProgress(for: levelId)
                wasAlreadyClearedBefore = previousProgress >= 1.0
                
                // 進捗を1.0（完了）として保存
                Level.saveProgress(1.0, for: levelId)
            }
        }
    }
    
    private func restartGame() {
        // ゲームをリセットして再開
        showResult = false
        showQuestionPreview = true
        currentQuestionIndex = 0
        questionResults = []
        inputValue = ""
        currentNumber = 0
        currentIndex = 0
        numbers = []
        isPlaying = false
        showAnswerInput = false
        isCorrect = false
        allQuestions = []
        wasAlreadyClearedBefore = false
        
        // 問題を準備して開始
        prepareQuestions()
    }
}

#Preview {
    FlashCalculationView(settings: GameSettings(
        packName: "バッタ",
        difficultyIndex: 0,
        digits: 1,
        count: 2,
        totalSeconds: 5.0
    ))
}

