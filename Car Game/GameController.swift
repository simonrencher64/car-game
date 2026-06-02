//
//  gameController.swift
//  Car Game
//
//  Created by Mobile on 6/1/26.
//

import Foundation
import Combine

class GameController: NSObject, ObservableObject {
    @Published var connectionManager: MPConnectionManager
    
    @Published var gameStarted = false
    @Published var isHost = false
    
    
    
    init(yourName: String){
        connectionManager = MPConnectionManager(yourName: yourName)
    }
    
    func startGame(isHost: Bool){
        self.isHost = isHost
        gameStarted = true
    }
}
