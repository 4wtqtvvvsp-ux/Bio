//
//  Pack.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import Foundation
import SwiftUI

struct Pack: Identifiable {
    let id: Int
    let name: String
    let iconName: String
    let levelIds: [Int]  // このパックに含まれるレベルIDのリスト
    
    var levels: [Level] {
        Level.allLevels.filter { levelIds.contains($0.id) }
    }
    
    var totalProgress: Double {
        guard !levelIds.isEmpty else { return 0.0 }
        // UserDefaultsから進捗を読み込んで計算
        let total = levelIds.reduce(0.0) { $0 + Level.getProgress(for: $1) }
        return total / Double(levelIds.count)
    }
    
    var progressPercentage: Int {
        Int(totalProgress * 100)
    }
}

extension Pack {
    static let allPacks: [Pack] = [
        // 20〜16級 → バッタ
        Pack(id: 1, name: "バッタ", iconName: "バッタ", levelIds: [20, 19, 18, 17, 16]),
        
        // 15〜11級 → カエル
        Pack(id: 2, name: "カエル", iconName: "カエル", levelIds: [15, 14, 13, 12, 11]),
        
        // 10〜6級 → ヘビ
        Pack(id: 3, name: "ヘビ", iconName: "ヘビ", levelIds: [10, 9, 8, 7, 6]),
        
        // 5〜1級 → ウサギ
        Pack(id: 4, name: "ウサギ", iconName: "ウサギ", levelIds: [5, 4, 3, 2, 1]),
        
        // 初段〜5段 → キツネ
        Pack(id: 5, name: "キツネ", iconName: "キツネ", levelIds: [0, -1, -2, -3, -4]),
        
        // 6段〜10段 → オオカミ
        Pack(id: 6, name: "オオカミ", iconName: "オオカミ", levelIds: [-5, -6, -7, -8, -9]),
        
        // 11段〜13段 → ワシ
        Pack(id: 7, name: "ワシ", iconName: "ワシ", levelIds: [-10, -11, -12]),
        
        // 14〜16段 → クロヒョウ
        Pack(id: 8, name: "クロヒョウ", iconName: "クロヒョウ", levelIds: [-13, -14, -15]),
        
        // 17〜19段 → ライオン
        Pack(id: 9, name: "ライオン", iconName: "ライオン", levelIds: [-16, -17, -18]),
        
        // 20段 → ティラノ
        Pack(id: 10, name: "ティラノ", iconName: "ティラノ", levelIds: [-19]),
    ]
}

