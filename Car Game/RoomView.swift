//
//  RoomView.swift
//  Car Game
//
//  Created by Mobile on 5/15/26.
//

import SwiftUI
import MultipeerConnectivity

struct RoomView: View {
    @EnvironmentObject var connectionManager: MPConnectionManager
    
    @State var isHost: Bool
    
    init(isHost: Bool){
        self.isHost = isHost
    }
    
    var body: some View {
        VStack(){
            Text("Players in the room:")
            List(connectionManager.session.connectedPeers, id: \.self) { peer in
                HStack {
                    Text(peer.displayName)
                }
            }
            if isHost {
                Button("Start Game") {
                    let gameMove = MPGameMove(action: .start)
                    connectionManager.send(gameMove: gameMove)
                    connectionManager.startGame(isHost: isHost)
                }
            }
        }
        .onAppear {
            if isHost {
                connectionManager.isHostingRoom = true
            } else {
                connectionManager.isHostingRoom = false
            }
        }
        .alert("Received join request from \(connectionManager.receivedInviteFrom?.displayName ?? "Unknown")", isPresented: $connectionManager.receivedInvite) {
            Button("Accept") {
                if let invitationHandler = connectionManager.invitationHandler {
                    invitationHandler(true, connectionManager.session)
                    
                }
            }
            Button("Reject") {
                if let invitationHandler = connectionManager.invitationHandler {
                    invitationHandler(false, nil)
                }
            }
        }
    }
    
}

#Preview {
    RoomView(isHost: false)
}
