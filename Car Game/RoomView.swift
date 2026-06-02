//
//  RoomView.swift
//  Car Game
//
//  Created by Mobile on 5/15/26.
//

import SwiftUI
import MultipeerConnectivity

struct RoomView: View {
    @EnvironmentObject var gameController: GameController
    
    
    
    
    
    var body: some View {
        VStack(){
            Text("Players in the room:")
            List(gameController.connectionManager.session.connectedPeers, id: \.self) { peer in
                HStack {
                    Text(peer.displayName)
                }
            }
            if gameController.isHost {
                Button("Start Game") {
                    let gameMove = MPGameMove(action: .start)
                    gameController.connectionManager.send(gameMove: gameMove)
                    gameController.startGame(isHost: true)
                }
            }
        }
        .onAppear {
            if gameController.isHost {
                gameController.connectionManager.isHostingRoom = true
            } else {
                gameController.connectionManager.isHostingRoom = false
            }
        }
        .alert("Received join request from \(gameController.connectionManager.receivedInviteFrom?.displayName ?? "Unknown")", isPresented: $gameController.connectionManager.receivedInvite) {
            Button("Accept") {
                if let invitationHandler = gameController.connectionManager.invitationHandler {
                    invitationHandler(true, gameController.connectionManager.session)
                    
                }
            }
            Button("Reject") {
                if let invitationHandler = gameController.connectionManager.invitationHandler {
                    invitationHandler(false, nil)
                }
            }
        }
    }
    
}

#Preview {
    RoomView()
}
