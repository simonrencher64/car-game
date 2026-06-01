//
//  GameScene.swift
//  Car Game
//
//  Created by Mobile on 2/9/26.
//

import SpriteKit
import GameplayKit

class GameScene: SKScene, SKPhysicsContactDelegate {
    var connectionManager: MPConnectionManager!
    
    let none: UInt32 = 0
    let carCategory: UInt32 = 0x1 << 0
    let wallCategory: UInt32 = 0x1 << 1
    
    //car handling variables
    var maxSpeed: CGFloat = 1500
    var acceleration: CGFloat = 1000
    var turnSpeed: CGFloat = 0.0015
    var turnDampner: CGFloat = 6
    
    //camera variables
    var cameraRotationDampner: CGFloat = 20
    var cameraScale: CGFloat = 6
    var cameraYOffset: CGFloat = 1000
    
    //road variables
    var roadSize: CGFloat = 1200
    var wallThickness: CGFloat = 50
    var roadSectionLength: CGFloat = 1000
    var trackLength = 100
    //generation variables
    var maxAngleChange = CGFloat(1)
    
    
    var leftButton = SKSpriteNode()
    var isLeftPressed: Bool = false
    var rightButton = SKSpriteNode()
    var isRightPressed: Bool = false
    var restartButton = SKSpriteNode()
    
    var car = SKSpriteNode()
    var cameraRotation = CGFloat(0)
    var turnValue = CGFloat(0)
    
    let sceneCamera = SKCameraNode()
    
    var roadAngleList: [CGFloat] = []
    var wall: SKSpriteNode!
    var roadSectionList = [SKNode]()
    var currentRoadSection: Int = 0
    
    var particle: SKSpriteNode!
    
    var time: CGFloat = 0
    let timerText = SKLabelNode()
    
    var endposition: CGPoint!
    
    
    
    override func didMove(to view: SKView) {
        
        self.physicsWorld.contactDelegate = self
        view.isMultipleTouchEnabled = true
        
        sceneCamera.xScale = cameraScale
        sceneCamera.yScale = cameraScale
        camera = sceneCamera
        self.addChild(camera!)
        
        timerText.fontSize = 100
        timerText.fontColor = .white
        timerText.position = CGPoint(x: 0, y: size.height/2 - 300)
        timerText.text = "\(time)"
        sceneCamera.addChild(timerText)
        
        leftButton = SKSpriteNode(color: .orange, size: CGSize(width: size.width, height: size.height))
        leftButton.position = CGPoint(x: -size.width/2, y: 0)
        leftButton.isHidden = true
        sceneCamera.addChild(leftButton)
        
        rightButton = SKSpriteNode(color: .red, size: CGSize(width: size.width, height: size.height))
        rightButton.position = CGPoint(x: size.width/2, y: 0)
        rightButton.isHidden = true
        sceneCamera.addChild(rightButton)
        
        restartButton = SKSpriteNode(color: .red, size: CGSize(width: 100, height: 100))
        restartButton.position = CGPoint(x: 0, y: size.height/2 - 100)
        sceneCamera.addChild(restartButton)
        
        car = SKSpriteNode(color: .blue, size: CGSize(width: 200, height: 100))
        car.position = CGPoint(x: 0, y: 0)
        car.physicsBody = SKPhysicsBody(rectangleOf: car.size)
        car.physicsBody?.categoryBitMask = carCategory
        car.physicsBody?.collisionBitMask = wallCategory
        addChild(car)
        
        
//        if (connectionManager.isHost){
//            generateTrack()
//            let nodeDataList: [nodeData]
//            for node in roadSectionList{
//                nodeDataList.append()
//            }
//            connectionManager.send(gameMove: )
//        }
        
        generateTrack()
        
        
    }
    
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        
        
        for touch in touches {
            let touchPosition = touch.location(in: self)
            let touchPositionConvertedToCamera = convert(touchPosition, to: sceneCamera)
            if restartButton.frame.contains(touchPositionConvertedToCamera){
                restartButton.color = .blue
                let nextScene = MenuScene(fileNamed: "MenuScene")
                nextScene?.scaleMode = .aspectFill
                let transition = SKTransition.fade(withDuration: 1.0)
                view?.presentScene(nextScene!, transition: transition)
                
            } else if leftButton.frame.contains(touchPositionConvertedToCamera){
                isLeftPressed = true
            } else if rightButton.frame.contains(touchPositionConvertedToCamera){
                isRightPressed = true
            }
            
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let touchPosition = touch.location(in: self)
            let touchPositionConvertedToCamera = convert(touchPosition, to: sceneCamera)
            if leftButton.frame.contains(touchPositionConvertedToCamera){
                isLeftPressed = false
            } else if rightButton.frame.contains(touchPositionConvertedToCamera){
                isRightPressed = false
            }
        }
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let touchPosition = touch.location(in: self)
            let touchPositionConvertedToCamera = convert(touchPosition, to: sceneCamera)
            if leftButton.frame.contains(touchPositionConvertedToCamera){
                isLeftPressed = false
            } else if rightButton.frame.contains(touchPositionConvertedToCamera){
                isRightPressed = false
            }
        }
    }
    
    
    override func update(_ currentTime: TimeInterval) {
        
        let dx = cos(car.zRotation) * acceleration
        let dy = sin(car.zRotation) * acceleration
        
        if isLeftPressed && isRightPressed{
            car.physicsBody?.applyForce(CGVector(dx: -dx, dy: -dy))
        } else {
            car.physicsBody?.applyForce(CGVector(dx: dx, dy: dy)) //apply forward velocity
        }
        
        
        
        
        let xVelocity = car.physicsBody!.velocity.dx
        let yVelocity = car.physicsBody!.velocity.dy
        var speed = sqrt(pow(xVelocity, 2) + pow(yVelocity, 2))
        
        
        
        if(speed > maxSpeed){
            let ratio = maxSpeed / speed
            car.physicsBody?.velocity = CGVector(dx: car.physicsBody!.velocity.dx * ratio, dy: car.physicsBody!.velocity.dy * ratio) //clamp speed to maxSpeed
        }
        
        
        
        speed = sqrt(pow(car.physicsBody!.velocity.dx, 2) + pow(car.physicsBody!.velocity.dy, 2)) //re-adjust speed value
        
        if isLeftPressed{
            turnValue = turnValue + (1-turnValue)/turnDampner
        }
        if isRightPressed{
            turnValue = turnValue + (-1-turnValue)/turnDampner
        }
        if isLeftPressed == false && isRightPressed == false{
            turnValue = turnValue + (0-turnValue)/turnDampner
        }
        
        car.physicsBody?.angularVelocity = speed * turnValue * turnSpeed //apply rotational velocity
        
        let newCameraRotation = atan2(car.physicsBody!.velocity.dy, car.physicsBody!.velocity.dx)
        
        if(speed > 1){
            cameraRotation += (shortestAngleChange(start: cameraRotation, end: newCameraRotation))/cameraRotationDampner
        }
        
        
        if cameraRotation > Double.pi{
            cameraRotation -= Double.pi*2
        } else if cameraRotation < -Double.pi{
            cameraRotation += Double.pi*2
        }
        
        let carVelocityAngle = atan2(car.physicsBody!.velocity.dy, car.physicsBody!.velocity.dx)
        var carDriftMagnitude = abs(shortestAngleChange(start: car.zRotation, end: carVelocityAngle))
        if carDriftMagnitude > 1{
            carDriftMagnitude = 1
        }
        
        driftParticle(x: car.position.x - cos(car.zRotation)*100 + cos(car.zRotation-Double.pi/2)*50, y: car.position.y - sin(car.zRotation)*100 + sin(car.zRotation-Double.pi/2)*50,rotation: carVelocityAngle, color: .black, strength: carDriftMagnitude-0.2)
        driftParticle(x: car.position.x - cos(car.zRotation)*100 + cos(car.zRotation+Double.pi/2)*50, y: car.position.y - sin(car.zRotation)*100 + sin(car.zRotation+Double.pi/2)*50,rotation: carVelocityAngle, color: .black, strength: carDriftMagnitude-0.2)
        

        sceneCamera.position.x = car.position.x + cos(cameraRotation) * cameraYOffset
        sceneCamera.position.y = car.position.y + sin(cameraRotation) * cameraYOffset
        sceneCamera.zRotation = cameraRotation - Double.pi/2
        
        
        if currentRoadSection < trackLength{
            let currentSectionPosition = roadSectionList[currentRoadSection].position
            let currentSectionDistancex = currentSectionPosition.x - car.position.x
            let currentSectionDistancey = currentSectionPosition.y - car.position.y
            let currentSectionDistance = sqrt(pow(currentSectionDistancex, 2) + pow(currentSectionDistancey, 2))
            
            if currentSectionDistance < roadSize/2{
                for (_, child) in roadSectionList[currentRoadSection].children.enumerated() {
                    if let sprite = child as? SKSpriteNode {
                        sprite.color = .blue
                        sprite.physicsBody?.categoryBitMask = wallCategory
                    }
                }
                if currentRoadSection >= 3{
                    for (_, child) in roadSectionList[currentRoadSection-3].children.enumerated() {
                        if let sprite = child as? SKSpriteNode {
                            sprite.color = .red
                            sprite.physicsBody?.categoryBitMask = none
                        }
                    }
                }
                currentRoadSection += 1
            }
        }
        
        
        if currentRoadSection >= 3{
            let pastSectionPosition = roadSectionList[currentRoadSection - 2].position
            let pastSectionDistancex = pastSectionPosition.x - car.position.x
            let pastSectionDistancey = pastSectionPosition.y - car.position.y
            let pastSectionDistance = sqrt(pow(pastSectionDistancex, 2) + pow(pastSectionDistancey, 2))
            
            if pastSectionDistance < roadSize/2{
                for (_, child) in roadSectionList[currentRoadSection - 3].children.enumerated() {
                    if let sprite = child as? SKSpriteNode {
                        sprite.color = .blue
                        sprite.physicsBody?.categoryBitMask = wallCategory
                    }
                }
                
                if currentRoadSection < trackLength{
                    for (_, child) in roadSectionList[currentRoadSection].children.enumerated() {
                        if let sprite = child as? SKSpriteNode {
                            sprite.color = .red
                            sprite.physicsBody?.categoryBitMask = none
                        }
                    }
                }
                currentRoadSection -= 1
            }
        }
        if currentRoadSection == trackLength{
            let nextScene = EndScene(fileNamed: "EndScene")
            nextScene?.scaleMode = .aspectFill
            nextScene?.finalScore = timerText.text ?? "no value"
            let transition = SKTransition.fade(withDuration: 1.0)
            self.view?.presentScene(nextScene!, transition: transition)
        }
        
        
        time += 1
        timerText.text = "\(round(time/60*10)/10)"
    }
    
    func shortestAngleChange(start: CGFloat, end: CGFloat) -> CGFloat{
        if abs(end - start) > Double.pi{
            //car.color = .orange
            if end < 0{
                car.color = .yellow
                return Double.pi-start + Double.pi+end
            } else {
                car.color = .orange
                return -Double.pi-start - (Double.pi-end)
            }
        } else {
            car.color = .blue
        }
        
        return end - start
    }
    
    func driftParticle(x: CGFloat, y: CGFloat, rotation: CGFloat, color: UIColor, strength: CGFloat){
        particle = SKSpriteNode(color: color, size: CGSize(width: 40, height: 20))
        particle.position = CGPoint(x: x, y: y)
        particle.zRotation = rotation
        particle.alpha = strength
        addChild(particle)
        let sequence = SKAction.sequence([SKAction.fadeOut(withDuration: 10*strength), SKAction.removeFromParent()])
        particle.run(sequence)
    }
    
    func generateTrack(){
        //Loop through creating track sections and putting each section in a list and adding it to the scene
        
        var roadPosition = CGPoint(x: 0, y: 0)
        var roadAngle = CGFloat(-Double.pi/2)
        
        for _ in 0..<trackLength{
            let (roadSection, newRoadPosition, newRoadAngle) = createRoadSection(angle: Double.random(in: -maxAngleChange...maxAngleChange), roadWidth: roadSize, roadLength: roadSectionLength, wallWidth: wallThickness)
            roadSectionList.append(roadSection)
            
            
            roadSection.zRotation = roadAngle
            roadSection.position = roadPosition
            
            let newRoadPositionDist = sqrt(pow(newRoadPosition.x, 2) + pow(newRoadPosition.y, 2))
            
            
            
            roadPosition.x += cos(roadAngle+newRoadAngle/2 + .pi/2) * newRoadPositionDist
            roadPosition.y += sin(roadAngle+newRoadAngle/2 + .pi/2) * newRoadPositionDist
            
            roadAngle += newRoadAngle
            
            addChild(roadSection)
        }
        
        
    }
    
    func createRoadSection(angle: CGFloat, roadWidth: CGFloat, roadLength: CGFloat, wallWidth: CGFloat)->(roadSection: SKNode, endingPoint: CGPoint, endingAngle: CGFloat){
        //Create the different road pieces and combine them into one sprite and return that sprite
        let (wallPositions, wallLengths, wallRotations, newRoadPosition, newRoadAngle) = getWallPositions(angle: angle, roadWidth: roadWidth, roadLength: roadLength)
        
        let roadSection = SKNode()
        
        for i in 0..<wallPositions.count {
            let wall = createWall(position: wallPositions[i], size: CGSize(width: wallWidth, height: wallLengths[i]), rotation: wallRotations[i])
            roadSection.addChild(wall)
        }
        
        return (roadSection, newRoadPosition, newRoadAngle)
        
    }
    
    func createWall(position: CGPoint, size: CGSize, rotation: CGFloat)->SKSpriteNode{
        //creates one rectangular sprite and returns it
        wall = SKSpriteNode(color: .red, size: size)
        wall.position = position
        wall.zRotation = rotation
        wall.physicsBody = SKPhysicsBody(rectangleOf: size)
        wall.physicsBody?.isDynamic = false
        wall.physicsBody?.categoryBitMask = none
        
        return wall
    }
    
    func getWallPositions(angle: CGFloat, roadWidth: CGFloat, roadLength: CGFloat)->(wallPositions: [CGPoint], wallLengths: [CGFloat], wallRotations: [CGFloat], endingPoint: CGPoint, endingRotation: CGFloat){
        //does the math to find the positions of all the walls
        
        //calculates necessary angles
        let rotAngle = angle + .pi/2
        let midAngle = rotAngle - angle/2
        
        //gets all the corner points of the road section
        let middle = CGPoint(x: 0, y: roadLength/2)
        
        let middleLeftx = middle.x + cos(midAngle+Double.pi/2)*((roadWidth/2)/cos(angle/2))
        let middleLefty = middle.y + sin(midAngle+Double.pi/2)*((roadWidth/2)/cos(angle/2))
        let middleLeft = CGPoint(x: middleLeftx, y: middleLefty)
        
        let middleRightx = middle.x + cos(midAngle-Double.pi/2)*((roadWidth/2)/cos(angle/2))
        let middleRighty = middle.y + sin(midAngle-Double.pi/2)*((roadWidth/2)/cos(angle/2))
        let middleRight = CGPoint(x: middleRightx, y: middleRighty)
        
        let topMiddle = CGPoint(x: cos(rotAngle)*(roadLength/2), y: middle.y + sin(rotAngle)*(roadLength/2))
        let topLeft = CGPoint(x: topMiddle.x + cos(rotAngle+Double.pi/2)*(roadWidth/2), y: topMiddle.y + sin(rotAngle+Double.pi/2)*(roadWidth/2))
        let topRight = CGPoint(x: topMiddle.x + cos(rotAngle-Double.pi/2)*(roadWidth/2), y: topMiddle.y + sin(rotAngle-Double.pi/2)*(roadWidth/2))
        
        
        //gets the position of the walls based on the points
        let bottomLeftWall = CGPoint(x: -roadWidth/2, y: middleLeft.y/2)
        let bottomRightWall = CGPoint(x: roadWidth/2, y: middleRight.y/2)
        
        let topLeftWall = CGPoint(x: middleLeft.x + (topLeft.x-middleLeft.x)/2, y: middleLeft.y + (topLeft.y-middleLeft.y)/2)
        let topRightWall = CGPoint(x: middleRight.x + (topRight.x-middleRight.x)/2, y: middleRight.y + (topRight.y-middleRight.y)/2)
        
        //gets the length of each wall
        let bottomLeftWallLength = middleLeft.y
        let bottomRightWallLength = middleRight.y
        let topLeftWallLength = sqrt(pow(middleLeft.x - topLeft.x, 2) + pow(middleLeft.y - topLeft.y, 2))
        let topRightWallLength = sqrt(pow(middleRight.x - topRight.x, 2) + pow(middleRight.y - topRight.y, 2))
        
        //gets rotations of each wall
        let bottomLeftWallRotation: CGFloat = 0
        let bottomRightWallRotation: CGFloat = 0
        let topLeftWallRotation = angle
        let topRightWallRotation = angle
        
        return ([bottomLeftWall, bottomRightWall, topLeftWall, topRightWall],
                [bottomLeftWallLength, bottomRightWallLength, topLeftWallLength, topRightWallLength],
                [bottomLeftWallRotation, bottomRightWallRotation, topLeftWallRotation, topRightWallRotation],
                topMiddle,
                angle
        )
    }
}
