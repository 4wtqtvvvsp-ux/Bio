//
//  _______App.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import SwiftUI

@main
struct _______App: App {
    init() {
        // アプリ起動時にBGMを開始
        BGMManager.shared.playBGMForCurrentRank()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
