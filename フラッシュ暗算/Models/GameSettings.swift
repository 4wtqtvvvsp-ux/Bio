//
//  GameSettings.swift
//  フラッシュ暗算
//
//  Created by Apple on 2025/12/10.
//

import Foundation

struct GameSettings {
    let packName: String
    let difficultyIndex: Int  // 0: Beginner, 1: Learner, 2: Riser, 3: Master, 4: Legend
    let digits: Int      // 桁数
    let count: Int       // 口数
    let totalSeconds: Double  // 総秒数
    
    // 1口あたりの表示時間（秒）
    var timePerNumber: Double {
        totalSeconds / Double(count)
    }
    
    // 全classの設定
    static func getSettings(packName: String, difficultyIndex: Int) -> GameSettings? {
        // レベルIDからレベル情報を取得するヘルパー関数
        func getLevelById(_ levelId: Int) -> Level? {
            return Level.allLevels.first { $0.id == levelId }
        }
        
        // Packから対応するレベルIDを取得
        guard let pack = Pack.allPacks.first(where: { $0.name == packName }),
              difficultyIndex >= 0 && difficultyIndex < pack.levelIds.count else {
            return nil
        }
        
        let levelId = pack.levelIds[difficultyIndex]
        guard let level = getLevelById(levelId) else {
            return nil
        }
        
        return GameSettings(
            packName: packName,
            difficultyIndex: difficultyIndex,
            digits: level.digits,
            count: level.count,
            totalSeconds: level.seconds
        )
    }
}



