//
//  TenKeyView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI
import AudioToolbox

struct TenKeyView: View {
    @Binding var inputValue: String
    let onConfirm: () -> Void
    @AppStorage("tenkey_sound_enabled") private var tenkeySoundEnabled: Bool = true
    
    var body: some View {
        VStack(spacing: 10) {
            // 上段: 1, 2, 3, 削除
            HStack(spacing: 10) {
                NumberButton(number: 1, inputValue: $inputValue)
                NumberButton(number: 2, inputValue: $inputValue)
                NumberButton(number: 3, inputValue: $inputValue)
                DeleteButton(inputValue: $inputValue)
            }
            
            // 中段、下段、最下段を横並びに
            HStack(alignment: .top, spacing: 10) {
                // 左側: 数字ボタン
                VStack(spacing: 10) {
                    // 中段: 4, 5, 6
                    HStack(spacing: 10) {
                        NumberButton(number: 4, inputValue: $inputValue)
                        NumberButton(number: 5, inputValue: $inputValue)
                        NumberButton(number: 6, inputValue: $inputValue)
                    }
                    
                    // 下段: 7, 8, 9
                    HStack(spacing: 10) {
                        NumberButton(number: 7, inputValue: $inputValue)
                        NumberButton(number: 8, inputValue: $inputValue)
                        NumberButton(number: 9, inputValue: $inputValue)
                    }
                    
                    // 最下段: 0（3つのボタン分の横幅）
                    HStack(spacing: 10) {
                        Button(action: {
                            // 効果音を再生（設定をチェック）
                            if tenkeySoundEnabled {
                                AudioServicesPlaySystemSound(1104)
                            }
                            // 入力値を追加
                            inputValue += "0"
                        }) {
                            Text("0")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(AppColors.accent)
                                .frame(width: 230, height: 70) // 3つのボタン分の幅 (70 * 3 + spacing * 2)
                                .background(AppColors.card)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(AppColors.accent.opacity(0.1), lineWidth: 1)
                                )
                        }
                    }
                }
                
                // 右側: Enterボタン（縦3行分：4,5,6、7,8,9、0の行）
                Button(action: {
                    onConfirm()
                }) {
                    Text("Enter")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 70, height: 230) // 3行分の高さ (70 * 3 + spacing * 2)
                        .background(AppColors.main)
                        .cornerRadius(8)
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

// 数字ボタン
struct NumberButton: View {
    let number: Int
    @Binding var inputValue: String
    @AppStorage("tenkey_sound_enabled") private var tenkeySoundEnabled: Bool = true
    
    // 効果音を再生（さりげないクリック音）
    private func playClickSound() {
        // 設定で効果音が有効な場合のみ再生
        if tenkeySoundEnabled {
            // SystemSoundID 1104: Tink（短くて控えめなクリック音）
            AudioServicesPlaySystemSound(1104)
        }
    }
    
    var body: some View {
        Button(action: {
            // 効果音を再生（設定をチェック）
            playClickSound()
            // 入力値を追加
            inputValue += "\(number)"
        }) {
            Text("\(number)")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(AppColors.accent)
                .frame(width: 70, height: 70)
                .background(AppColors.card)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(AppColors.accent.opacity(0.1), lineWidth: 1)
                )
        }
    }
}

// 削除ボタン
struct DeleteButton: View {
    @Binding var inputValue: String
    
    var body: some View {
        Button(action: {
            if !inputValue.isEmpty {
                inputValue.removeLast()
            }
        }) {
            Image(systemName: "delete.left")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(AppColors.accent)
                .frame(width: 70, height: 70)
                .background(AppColors.card)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(AppColors.accent.opacity(0.1), lineWidth: 1)
                )
        }
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var input = ""
        var body: some View {
            TenKeyView(inputValue: $input, onConfirm: {})
        }
    }
    return PreviewWrapper()
}

