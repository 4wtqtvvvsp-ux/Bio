//
//  Level.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import Foundation

struct Level: Identifiable {
    let id: Int
    let name: String
    let digits: Int      // 桁数
    let count: Int       // 口数
    let seconds: Double  // 秒数
    var progress: Double // 進捗率 (0.0 - 1.0)
    
    var progressPercentage: Int {
        Int(progress * 100)
    }
    
    var isCompleted: Bool {
        progress >= 1.0
    }
    
    // UserDefaultsから進捗を読み込む
    static func getProgress(for levelId: Int) -> Double {
        let key = "level_progress_\(levelId)"
        return UserDefaults.standard.double(forKey: key)
    }
    
    // UserDefaultsに進捗を保存
    static func saveProgress(_ progress: Double, for levelId: Int) {
        let key = "level_progress_\(levelId)"
        UserDefaults.standard.set(progress, forKey: key)
    }
    
    // 現在の進捗を取得（UserDefaultsから読み込む）
    var currentProgress: Double {
        Level.getProgress(for: id)
    }
    
    // 現在の進捗に基づいて完了状態を判定
    var isCurrentlyCompleted: Bool {
        currentProgress >= 1.0
    }
}

// 20級から20段までのレベルデータ
extension Level {
    static let allLevels: [Level] = [
        // 20級（完了済み）
        Level(id: 20, name: "20級", digits: 1, count: 2, seconds: 5.0, progress: 1.0),
        // 19級から1級まで
        Level(id: 19, name: "19級", digits: 1, count: 3, seconds: 5.0, progress: 0.0),
        Level(id: 18, name: "18級", digits: 1, count: 5, seconds: 7.0, progress: 0.0),
        Level(id: 17, name: "17級", digits: 1, count: 8, seconds: 10.0, progress: 0.0),
        Level(id: 16, name: "16級", digits: 1, count: 10, seconds: 12.0, progress: 0.0),
        Level(id: 15, name: "15級", digits: 1, count: 12, seconds: 15.0, progress: 0.0),
        Level(id: 14, name: "14級", digits: 1, count: 15, seconds: 15.0, progress: 0.0),
        Level(id: 13, name: "13級", digits: 1, count: 20, seconds: 15.0, progress: 0.0),
        Level(id: 12, name: "12級", digits: 2, count: 10, seconds: 10.0, progress: 0.0),
        Level(id: 11, name: "11級", digits: 2, count: 15, seconds: 15.0, progress: 0.0),
        Level(id: 10, name: "10級", digits: 2, count: 2, seconds: 4.0, progress: 0.0),
        Level(id: 9, name: "9級", digits: 2, count: 3, seconds: 6.0, progress: 0.0),
        Level(id: 8, name: "8級", digits: 2, count: 4, seconds: 7.0, progress: 0.0),
        Level(id: 7, name: "7級", digits: 2, count: 5, seconds: 8.0, progress: 0.0),
        Level(id: 6, name: "6級", digits: 2, count: 6, seconds: 9.0, progress: 0.0),
        Level(id: 5, name: "5級", digits: 2, count: 7, seconds: 10.0, progress: 0.0),
        Level(id: 4, name: "4級", digits: 2, count: 8, seconds: 11.0, progress: 0.0),
        Level(id: 3, name: "3級", digits: 2, count: 10, seconds: 12.0, progress: 0.0),
        Level(id: 2, name: "2級", digits: 2, count: 12, seconds: 12.0, progress: 0.0),
        Level(id: 1, name: "1級", digits: 2, count: 15, seconds: 13.0, progress: 0.0),
        // 初段から20段まで
        Level(id: 0, name: "初段", digits: 2, count: 15, seconds: 10.0, progress: 0.0),
        Level(id: -1, name: "2段", digits: 3, count: 4, seconds: 4.0, progress: 0.0),
        Level(id: -2, name: "3段", digits: 3, count: 6, seconds: 5.0, progress: 0.0),
        Level(id: -3, name: "4段", digits: 3, count: 8, seconds: 6.0, progress: 0.0),
        Level(id: -4, name: "5段", digits: 3, count: 10, seconds: 7.0, progress: 0.0),
        Level(id: -5, name: "6段", digits: 3, count: 12, seconds: 8.0, progress: 0.0),
        Level(id: -6, name: "7段", digits: 3, count: 15, seconds: 8.0, progress: 0.0),
        Level(id: -7, name: "8段", digits: 3, count: 15, seconds: 6.0, progress: 0.0),
        Level(id: -8, name: "9段", digits: 3, count: 15, seconds: 4.5, progress: 0.0),
        Level(id: -9, name: "10段", digits: 3, count: 15, seconds: 3.0, progress: 0.0),
        Level(id: -10, name: "11段", digits: 3, count: 15, seconds: 2.8, progress: 0.0),
        Level(id: -11, name: "12段", digits: 3, count: 15, seconds: 2.6, progress: 0.0),
        Level(id: -12, name: "13段", digits: 3, count: 15, seconds: 2.4, progress: 0.0),
        Level(id: -13, name: "14段", digits: 3, count: 15, seconds: 2.2, progress: 0.0),
        Level(id: -14, name: "15段", digits: 3, count: 15, seconds: 2.0, progress: 0.0),
        Level(id: -15, name: "16段", digits: 3, count: 15, seconds: 1.9, progress: 0.0),
        Level(id: -16, name: "17段", digits: 3, count: 15, seconds: 1.8, progress: 0.0),
        Level(id: -17, name: "18段", digits: 3, count: 15, seconds: 1.7, progress: 0.0),
        Level(id: -18, name: "19段", digits: 3, count: 15, seconds: 1.6, progress: 0.0),
        Level(id: -19, name: "20段", digits: 3, count: 15, seconds: 1.5, progress: 0.0),
    ]
}

