//
//  GameViewController.swift
//  SpaceGame
//
//  Created by Mobile on 4/7/26.
//

import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let scene = MenuScene(fileNamed: "MenuScene") {
            let skView = self.view as! SKView
            // Set the scale mode to scale to fit the window
            scene.scaleMode = .aspectFill
            
            skView.ignoresSiblingOrder = true
            
            skView.showsFPS = true
            skView.showsNodeCount = true
            
            // Present the scene
            skView.presentScene(scene)
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .allButUpsideDown
        } else {
            return .all
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}
