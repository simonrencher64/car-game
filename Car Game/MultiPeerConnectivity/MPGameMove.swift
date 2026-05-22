//
//  MPGameMove.swift
//  Car Game
//
//  Created by Mobile on 5/12/26.
//

import Foundation
import SpriteKit

struct MPGameMove: Codable {
    enum Action: Int, Codable {
        case start, move, reset, end, track
    }
    let action: Action
    let trackData: trackData?
    
    func data() -> Data? {
        try? JSONEncoder().encode(self)
    }
}

struct trackData: Codable {
    let angleList: [CGFloat]
    let roadSize: CGFloat
    let wallThickness: CGFloat
    let roadSectionLength: CGFloat
    let trackLength: CGFloat
}
