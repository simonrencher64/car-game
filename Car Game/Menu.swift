//
//  Menu.swift
//  Car Game
//
//  Created by Mobile on 5/12/26.
//

import SwiftUI
import SpriteKit



struct UsernameView: View {
    @State private var username: String = ""
    @State private var isInputCompleted: Bool = false
    
    var body: some View {
        if isInputCompleted {
            Menu(yourName: username)
        } else {
            VStack(spacing: 20) {
                Text("Enter your name")
                    .font(.headline)
                
                TextField("Name", text: $username)
                    .textFieldStyle(.roundedBorder)
                    .padding()
                
                Button("Continue") {
                    if !username.isEmpty {
                        isInputCompleted = true
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(username.isEmpty)
            }
            .padding()
        }
    }
}

struct Menu: View {
    @State private var hasEnteredRoom = false
//    @StateObject var connectionManager: MPConnectionManager
    @StateObject var gameController: GameController
    @State private var username: String = ""
    @State var startGame = false
    
    var scene: SKScene {
        print("scene called")
        let scene = GameScene(fileNamed: "GameScene")
        scene?.scaleMode = .aspectFill
        scene?.gameController = gameController
        return scene!
    
    }
    
    init(yourName: String) {
        let yourName = yourName
        username = yourName
        //_connectionManager = StateObject(wrappedValue: MPConnectionManager(yourName: yourName))
        _gameController = StateObject(wrappedValue: GameController(yourName: yourName))
    }
    
    
    

    
    var body: some View {
            VStack {
                if gameController.gameStarted {
                    
                    SpriteView(scene: scene)
                        .ignoresSafeArea()
                } else if hasEnteredRoom {
                    RoomView()
                        .environmentObject(gameController)
                } else {
                    MPPeersView(hasEnteredRoom: $hasEnteredRoom)
                        .environmentObject(gameController)
                    Button("Create Room") {
                        hasEnteredRoom = true
                        gameController.isHost = true
                    }.buttonStyle(.borderedProminent)
                    Text(username)
                }
                
                
            }
        }
}



#Preview {
    UsernameView()
}
