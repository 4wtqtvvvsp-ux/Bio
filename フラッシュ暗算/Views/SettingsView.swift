//
//  SettingsView.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("tenkey_sound_enabled") private var tenkeySoundEnabled: Bool = true
    @AppStorage("bgm_enabled") private var bgmEnabled: Bool = true
    @AppStorage("bgm_volume") private var bgmVolume: Double = 0.5
    @State private var showClassInfo: Bool = false
    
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
                    
                    Text("設定")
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
                
                // 設定項目
                VStack(spacing: 0) {
                    // 効果音設定
                    HStack {
                        Text("テンキー効果音")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(AppColors.accent)
                        
                        Spacer()
                        
                        Toggle("", isOn: $tenkeySoundEnabled)
                            .labelsHidden()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(AppColors.card)
                    
                    Divider()
                        .background(AppColors.accent.opacity(0.1))
                    
                    // BGM設定
                    VStack(spacing: 12) {
                        HStack {
                            Text("BGM")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(AppColors.accent)
                            
                            Spacer()
                            
                            Toggle("", isOn: Binding(
                                get: { bgmEnabled },
                                set: { newValue in
                                    bgmEnabled = newValue
                                    // BGMのオン/オフを反映
                                    if newValue {
                                        BGMManager.shared.playBGMForCurrentRank()
                                    } else {
                                        BGMManager.shared.stopBGM()
                                    }
                                }
                            ))
                            .labelsHidden()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        
                        // 音量スライダー（BGMが有効な場合のみ表示）
                        if bgmEnabled {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("音量")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppColors.accent.opacity(0.7))
                                    
                                    Spacer()
                                    
                                    Text("\(Int(bgmVolume * 100))%")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(AppColors.accent.opacity(0.7))
                                }
                                .padding(.horizontal, 20)
                                
                                Slider(value: Binding(
                                    get: { bgmVolume },
                                    set: { newValue in
                                        bgmVolume = newValue
                                        // 音量を反映
                                        BGMManager.shared.setVolume(newValue)
                                    }
                                ), in: 0.0...1.0)
                                .tint(AppColors.main)
                                .padding(.horizontal, 20)
                            }
                            .padding(.bottom, 16)
                        }
                    }
                    .background(AppColors.card)
                    
                    Divider()
                        .background(AppColors.accent.opacity(0.1))
                    
                    // classについて
                    Button(action: {
                        showClassInfo = true
                    }) {
                        HStack {
                            Text("classについて")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(AppColors.accent)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AppColors.accent.opacity(0.6))
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(AppColors.card)
                    }
                    
                    Divider()
                        .background(AppColors.accent.opacity(0.1))
                }
                .padding(.top, 20)
                
                Spacer()
            }
        }
        .onAppear {
            // 設定画面が表示されたときに現在の設定を反映
            applyBGMSettings()
        }
        .sheet(isPresented: $showClassInfo) {
            ClassInfoView()
        }
    }
    
    // BGM設定を適用
    private func applyBGMSettings() {
        if bgmEnabled {
            BGMManager.shared.playBGMForCurrentRank()
        } else {
            BGMManager.shared.stopBGM()
        }
        BGMManager.shared.setVolume(bgmVolume)
    }
}

#Preview {
    SettingsView()
}

