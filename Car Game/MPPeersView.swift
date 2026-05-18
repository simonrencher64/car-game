//
//  MPPeersView.swift
//  Car Game
//
//  Created by Mobile on 5/13/26.
//

import SwiftUI
import MultipeerConnectivity

struct MPPeersView: View {
    
    @EnvironmentObject var connectionManager: MPConnectionManager
    //@EnvironmentObject var game: GameService
    @Binding var hasEnteredRoom: Bool
    var body: some View {
        VStack {
            Text("Available Rooms")
            List(connectionManager.availablePeers, id: \.self) { peer in
                HStack {
                    Text(peer.displayName)
                    Spacer()
                    Button("Select") {
                        connectionManager.nearbyServiceBrowser.invitePeer(peer, to: connectionManager.session, withContext: nil, timeout: 30)
                        
                    }
                    .buttonStyle(.borderedProminent)
                }
                
            }
        }
        .onAppear {
            connectionManager.startBrowsing()
        }
        .onDisappear {
            connectionManager.stopBrowsing()
        }
        .onChange(of: connectionManager.paired) { newValue in
            hasEnteredRoom = newValue
        }
    }
}

struct MPPeersView_Previews: PreviewProvider {
    static var previews: some View {
        MPPeersView(hasEnteredRoom: .constant(false))
            .environmentObject(MPConnectionManager(yourName: "Sample"))
            //.environmentObject(GameService())
    }
}

