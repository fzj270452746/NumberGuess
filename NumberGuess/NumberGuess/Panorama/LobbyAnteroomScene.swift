import SpriteKit

class LobbyAnteroomScene: SKScene {
    private var backdropNode: SKSpriteNode!
    private var emblemTitle: SKLabelNode!
    private var subtitleLabel: SKLabelNode!
    private var inaugurateButton: SKSpriteNode!
    private var coinageDisplay: SKNode!
    private var echelonDisplay: SKNode!
    private var statisticsDisplay: SKNode!

    override func didMove(to view: SKView) {
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        composeBackdropCanvas()
        composeFloatingParticles()
        composeTitleEmblem()
        composeStatisticsPanel()
        composeInaugurateButton()
        composeGuidebookButton()
        RealmTransitionArbiter.sovereign.celestialView = view
    }

    // MARK: - Backdrop

    private func composeBackdropCanvas() {
        backdropNode = SKSpriteNode.fabricateBackdrop(
            chromaticSize: size,
            zenith: ChromaticPalette.glacialAzure,
            nadir: ChromaticPalette.seraphicLavender
        )
        addChild(backdropNode)
    }

    // MARK: - Floating Particles

    private func composeFloatingParticles() {
        for _ in 0..<15 {
            let radius = CGFloat.random(in: 3...8)
            let particle = SKShapeNode(circleOfRadius: radius)
            particle.fillColor = UIColor.white.withAlphaComponent(CGFloat.random(in: 0.08...0.2))
            particle.strokeColor = .clear
            particle.position = CGPoint(
                x: CGFloat.random(in: -size.width/2...size.width/2),
                y: CGFloat.random(in: -size.height/2...size.height/2)
            )
            particle.zPosition = -50
            addChild(particle)

            let duration = Double.random(in: 3...7)
            let moveUp = SKAction.moveBy(x: CGFloat.random(in: -30...30),
                                          y: CGFloat.random(in: 40...100),
                                          duration: duration)
            let fadeOut = SKAction.fadeOut(withDuration: duration)
            let reset = SKAction.run {
                particle.position = CGPoint(
                    x: CGFloat.random(in: -self.size.width/2...self.size.width/2),
                    y: -self.size.height/2 - 20
                )
                particle.alpha = CGFloat.random(in: 0.08...0.2)
            }
            particle.run(SKAction.repeatForever(SKAction.sequence([
                SKAction.group([moveUp, fadeOut]),
                reset
            ])))
        }
    }

    // MARK: - Title

    private func composeTitleEmblem() {
        emblemTitle = SKLabelNode()
        emblemTitle.text = "Number Guess"
        emblemTitle.fontSize = 38
        emblemTitle.fontColor = .white
        emblemTitle.fontName = "AvenirNext-Heavy"
        emblemTitle.verticalAlignmentMode = .center
        emblemTitle.horizontalAlignmentMode = .center
        emblemTitle.position = CGPoint(x: 0, y: size.height * 0.3)
        emblemTitle.zPosition = 10
        addChild(emblemTitle)

        let shadowTitle = SKLabelNode()
        shadowTitle.text = "Number Guess"
        shadowTitle.fontSize = 38
        shadowTitle.fontColor = UIColor.black.withAlphaComponent(0.15)
        shadowTitle.fontName = "AvenirNext-Heavy"
        shadowTitle.verticalAlignmentMode = .center
        shadowTitle.horizontalAlignmentMode = .center
        shadowTitle.position = CGPoint(x: 2, y: size.height * 0.3 - 2)
        shadowTitle.zPosition = 9
        addChild(shadowTitle)

        subtitleLabel = SKLabelNode()
        subtitleLabel.text = "Evolution"
        subtitleLabel.fontSize = 18
        subtitleLabel.fontColor = UIColor.white.withAlphaComponent(0.8)
        subtitleLabel.fontName = "AvenirNext-Medium"
        subtitleLabel.verticalAlignmentMode = .center
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.position = CGPoint(x: 0, y: size.height * 0.3 - 32)
        subtitleLabel.zPosition = 10
        addChild(subtitleLabel)

        emblemTitle.enactPulseAnimation(magnitude: 1.03, cadence: 2.0)
    }

    // MARK: - Statistics Panel

    private func composeStatisticsPanel() {
        let vault = PersistenceChamberlain.warden
        let panelWidth = size.width * 0.8
        let panelHeight: CGFloat = 120

        let panelBg = SKShapeNode(rectOf: CGSize(width: panelWidth, height: panelHeight), cornerRadius: 16)
        panelBg.fillColor = UIColor.white.withAlphaComponent(0.15)
        panelBg.strokeColor = UIColor.white.withAlphaComponent(0.3)
        panelBg.lineWidth = 1
        panelBg.position = CGPoint(x: 0, y: size.height * 0.08)
        panelBg.zPosition = 10
        addChild(panelBg)

        let colWidth = panelWidth / 3

        // Coins
        let coinIcon = SKSpriteNode(imageNamed: "icon_coin")
        coinIcon.size = CGSize(width: 28, height: 28)
        coinIcon.position = CGPoint(x: -colWidth, y: size.height * 0.08 + 18)
        coinIcon.zPosition = 11
        addChild(coinIcon)

        let coinLabel = SKLabelNode()
        coinLabel.text = "\(vault.retrieveCoinageBalance())"
        coinLabel.fontSize = 18
        coinLabel.fontColor = ChromaticPalette.luminescentAmber
        coinLabel.fontName = "AvenirNext-Bold"
        coinLabel.verticalAlignmentMode = .center
        coinLabel.horizontalAlignmentMode = .center
        coinLabel.position = CGPoint(x: -colWidth, y: size.height * 0.08 - 14)
        coinLabel.zPosition = 11
        addChild(coinLabel)

        let coinTitle = SKLabelNode()
        coinTitle.text = "Coins"
        coinTitle.fontSize = 11
        coinTitle.fontColor = UIColor.white.withAlphaComponent(0.6)
        coinTitle.fontName = "AvenirNext-Medium"
        coinTitle.verticalAlignmentMode = .center
        coinTitle.horizontalAlignmentMode = .center
        coinTitle.position = CGPoint(x: -colWidth, y: size.height * 0.08 - 36)
        coinTitle.zPosition = 11
        addChild(coinTitle)

        // Level
        let lvlIcon = SKSpriteNode(imageNamed: "icon_level")
        lvlIcon.size = CGSize(width: 28, height: 28)
        lvlIcon.position = CGPoint(x: 0, y: size.height * 0.08 + 18)
        lvlIcon.zPosition = 11
        addChild(lvlIcon)

        let lvlLabel = SKLabelNode()
        lvlLabel.text = "Lv.\(vault.retrieveHighestEchelon())"
        lvlLabel.fontSize = 18
        lvlLabel.fontColor = .white
        lvlLabel.fontName = "AvenirNext-Bold"
        lvlLabel.verticalAlignmentMode = .center
        lvlLabel.horizontalAlignmentMode = .center
        lvlLabel.position = CGPoint(x: 0, y: size.height * 0.08 - 14)
        lvlLabel.zPosition = 11
        addChild(lvlLabel)

        let lvlTitle = SKLabelNode()
        lvlTitle.text = "Level"
        lvlTitle.fontSize = 11
        lvlTitle.fontColor = UIColor.white.withAlphaComponent(0.6)
        lvlTitle.fontName = "AvenirNext-Medium"
        lvlTitle.verticalAlignmentMode = .center
        lvlTitle.horizontalAlignmentMode = .center
        lvlTitle.position = CGPoint(x: 0, y: size.height * 0.08 - 36)
        lvlTitle.zPosition = 11
        addChild(lvlTitle)

        // Streak
        let streakIcon = SKSpriteNode(imageNamed: "icon_combo")
        streakIcon.size = CGSize(width: 28, height: 28)
        streakIcon.position = CGPoint(x: colWidth, y: size.height * 0.08 + 18)
        streakIcon.zPosition = 11
        addChild(streakIcon)

        let streakLabel = SKLabelNode()
        streakLabel.text = "\(vault.retrieveStreakCount())"
        streakLabel.fontSize = 18
        streakLabel.fontColor = ChromaticPalette.effervescentCoral
        streakLabel.fontName = "AvenirNext-Bold"
        streakLabel.verticalAlignmentMode = .center
        streakLabel.horizontalAlignmentMode = .center
        streakLabel.position = CGPoint(x: colWidth, y: size.height * 0.08 - 14)
        streakLabel.zPosition = 11
        addChild(streakLabel)

        let streakTitle = SKLabelNode()
        streakTitle.text = "Streak"
        streakTitle.fontSize = 11
        streakTitle.fontColor = UIColor.white.withAlphaComponent(0.6)
        streakTitle.fontName = "AvenirNext-Medium"
        streakTitle.verticalAlignmentMode = .center
        streakTitle.horizontalAlignmentMode = .center
        streakTitle.position = CGPoint(x: colWidth, y: size.height * 0.08 - 36)
        streakTitle.zPosition = 11
        addChild(streakTitle)
    }

    // MARK: - Start Button

    private func composeInaugurateButton() {
        inaugurateButton = SKSpriteNode(imageNamed: "btn_start")
        let targetWidth = size.width * 0.6
        let aspectRatio = inaugurateButton.size.height / inaugurateButton.size.width
        inaugurateButton.size = CGSize(width: targetWidth, height: targetWidth * aspectRatio)
        inaugurateButton.position = CGPoint(x: 0, y: -size.height * 0.18)
        inaugurateButton.zPosition = 10
        addChild(inaugurateButton)
        inaugurateButton.enactBounceEntrance(from: 0.0, duration: 0.5)

        // Version label
        let versionLabel = SKLabelNode()
        versionLabel.text = "v1.0"
        versionLabel.fontSize = 11
        versionLabel.fontColor = UIColor.white.withAlphaComponent(0.4)
        versionLabel.fontName = "AvenirNext-Regular"
        versionLabel.verticalAlignmentMode = .center
        versionLabel.horizontalAlignmentMode = .center
        versionLabel.position = CGPoint(x: 0, y: -size.height * 0.45)
        versionLabel.zPosition = 10
        addChild(versionLabel)
    }

    // MARK: - Guidebook Button

    private func composeGuidebookButton() {
        let helpBtn = ReliquaryButtonNode(
            inscription: "How to Play",
            extent: CGSize(width: 140, height: 40),
            zenithHue: UIColor.white.withAlphaComponent(0.3),
            nadirHue: UIColor.white.withAlphaComponent(0.15),
            textHue: .white,
            fontSize: 14
        ) { [weak self] in
            self?.presentGuidebook()
        }
        helpBtn.position = CGPoint(x: 0, y: -size.height * 0.3)
        helpBtn.zPosition = 10
        addChild(helpBtn)
        helpBtn.enactBounceEntrance(from: 0.0, duration: 0.5)
    }

    private func presentGuidebook() {
        let guidebook = GuidebookOverlayNode(canvasSize: size)
        addChild(guidebook)
    }

    // MARK: - Navigation

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        if inaugurateButton.contains(loc) {
            inaugurateButton.run(SKAction.scale(to: 0.92, duration: 0.08))
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        if inaugurateButton.contains(loc) {
            inaugurateButton.run(SKAction.scale(to: 1.0, duration: 0.08))
            let echelon = PersistenceChamberlain.warden.retrieveHighestEchelon()
            inaugurateGameSession(echelon: echelon)
        } else {
            inaugurateButton.run(SKAction.scale(to: 1.0, duration: 0.08))
        }
    }

    private func inaugurateGameSession(echelon: Int) {
        RealmTransitionArbiter.sovereign.translocateToArena(echelon: echelon)
    }
}
