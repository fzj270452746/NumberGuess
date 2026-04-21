import SpriteKit

class TriumphEpilogueScene: SKScene {
    var concludedEchelon: Int = 1
    var accruedMerit: Int = 0
    var dispensedCoinage: Int = 0
    var bestowedRank: VerdictRank = .baseline
    var attemptsExpended: Int = 0
    var maxAttempts: Int = 0

    private var backdropNode: SKSpriteNode!

    override func didMove(to view: SKView) {
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        composeVictoryBackdrop()
        composeVictoryTitle()
        composeInsigniaPlacard()
        composeStatisticsSummary()
        composeRewardDisplay()
        composeNavigationButtons()
        composeConfettiParticles()
    }

    // MARK: - Backdrop

    private func composeVictoryBackdrop() {
        let bgTexture = SKTexture(imageNamed: "bg_victory")
        backdropNode = SKSpriteNode(texture: bgTexture, size: size)
        backdropNode.zPosition = -100
        addChild(backdropNode)

        let overlayNode = SKSpriteNode(
            texture: ChromaticPalette.fabricateGradientTexture(
                magnitude: size,
                zenithHue: UIColor.black.withAlphaComponent(0.1),
                nadirHue: UIColor.black.withAlphaComponent(0.4)
            ),
            size: size
        )
        overlayNode.zPosition = -99
        addChild(overlayNode)
    }

    // MARK: - Title

    private func composeVictoryTitle() {
        let titleLabel = SKLabelNode()
        titleLabel.text = "Victory!"
        titleLabel.fontSize = 42
        titleLabel.fontColor = ChromaticPalette.luminescentAmber
        titleLabel.fontName = "AvenirNext-Heavy"
        titleLabel.verticalAlignmentMode = .center
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.position = CGPoint(x: 0, y: size.height * 0.34)
        titleLabel.zPosition = 10
        addChild(titleLabel)

        titleLabel.setScale(0)
        let scaleUp = SKAction.scale(to: 1.1, duration: 0.4)
        scaleUp.timingMode = .easeOut
        let scaleNormal = SKAction.scale(to: 1.0, duration: 0.15)
        titleLabel.run(SKAction.sequence([scaleUp, scaleNormal]))

        let levelLabel = SKLabelNode()
        levelLabel.text = "Level \(concludedEchelon) Complete"
        levelLabel.fontSize = 16
        levelLabel.fontColor = UIColor.white.withAlphaComponent(0.8)
        levelLabel.fontName = "AvenirNext-Medium"
        levelLabel.verticalAlignmentMode = .center
        levelLabel.horizontalAlignmentMode = .center
        levelLabel.position = CGPoint(x: 0, y: size.height * 0.34 - 32)
        levelLabel.zPosition = 10
        addChild(levelLabel)
        levelLabel.alpha = 0
        levelLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.3),
            SKAction.fadeIn(withDuration: 0.3)
        ]))
    }

    // MARK: - Badge

    private func composeInsigniaPlacard() {
        let placard = InsigniaPlacardNode(verdictRank: bestowedRank, placardSize: 90)
        placard.position = CGPoint(x: 0, y: size.height * 0.15)
        placard.zPosition = 10
        addChild(placard)
    }

    // MARK: - Statistics

    private func composeStatisticsSummary() {
        let panelBg = SKShapeNode(rectOf: CGSize(width: size.width * 0.8, height: 100), cornerRadius: 16)
        panelBg.fillColor = UIColor.white.withAlphaComponent(0.15)
        panelBg.strokeColor = UIColor.white.withAlphaComponent(0.3)
        panelBg.lineWidth = 1
        panelBg.position = CGPoint(x: 0, y: -size.height * 0.02)
        panelBg.zPosition = 10
        addChild(panelBg)

        let stats: [(String, String)] = [
            ("Attempts", "\(attemptsExpended)/\(maxAttempts)"),
            ("Score", "\(accruedMerit)"),
            ("Streak", "\(CascadeStreakLedger.sentinel.consecutiveTriumphs)")
        ]

        let colWidth = (size.width * 0.8) / CGFloat(stats.count)
        let startX = -(size.width * 0.8) / 2 + colWidth / 2

        for (index, stat) in stats.enumerated() {
            let x = startX + CGFloat(index) * colWidth
            let y = -size.height * 0.02

            let valueLabel = SKLabelNode()
            valueLabel.text = stat.1
            valueLabel.fontSize = 22
            valueLabel.fontColor = .white
            valueLabel.fontName = "AvenirNext-Bold"
            valueLabel.verticalAlignmentMode = .center
            valueLabel.horizontalAlignmentMode = .center
            valueLabel.position = CGPoint(x: x, y: y + 14)
            valueLabel.zPosition = 11
            addChild(valueLabel)

            let titleLabel = SKLabelNode()
            titleLabel.text = stat.0
            titleLabel.fontSize = 12
            titleLabel.fontColor = UIColor.white.withAlphaComponent(0.6)
            titleLabel.fontName = "AvenirNext-Medium"
            titleLabel.verticalAlignmentMode = .center
            titleLabel.horizontalAlignmentMode = .center
            titleLabel.position = CGPoint(x: x, y: y - 16)
            titleLabel.zPosition = 11
            addChild(titleLabel)
        }

        panelBg.alpha = 0
        panelBg.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.5),
            SKAction.fadeIn(withDuration: 0.3)
        ]))
        children.filter({ $0 !== panelBg && $0.zPosition == 11 }).forEach { node in
            node.alpha = 0
            node.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.6),
                SKAction.fadeIn(withDuration: 0.3)
            ]))
        }
    }

    // MARK: - Reward

    private func composeRewardDisplay() {
        let coinIcon = SKSpriteNode(imageNamed: "icon_coin")
        coinIcon.size = CGSize(width: 30, height: 30)
        coinIcon.position = CGPoint(x: -40, y: -size.height * 0.14)
        coinIcon.zPosition = 10
        addChild(coinIcon)

        let coinLabel = SKLabelNode()
        coinLabel.text = "+\(dispensedCoinage)"
        coinLabel.fontSize = 28
        coinLabel.fontColor = ChromaticPalette.luminescentAmber
        coinLabel.fontName = "AvenirNext-Bold"
        coinLabel.verticalAlignmentMode = .center
        coinLabel.horizontalAlignmentMode = .left
        coinLabel.position = CGPoint(x: -10, y: -size.height * 0.14)
        coinLabel.zPosition = 10
        addChild(coinLabel)

        let multiplierText = CascadeStreakLedger.sentinel.multiplierLabel
        if !multiplierText.isEmpty {
            let multLabel = SKLabelNode()
            multLabel.text = multiplierText
            multLabel.fontSize = 16
            multLabel.fontColor = ChromaticPalette.effervescentCoral
            multLabel.fontName = "AvenirNext-Bold"
            multLabel.verticalAlignmentMode = .center
            multLabel.horizontalAlignmentMode = .left
            multLabel.position = CGPoint(x: coinLabel.position.x + 70, y: -size.height * 0.14)
            multLabel.zPosition = 10
            addChild(multLabel)
        }

        coinIcon.alpha = 0
        coinLabel.alpha = 0
        let delay = SKAction.wait(forDuration: 0.8)
        let fadeIn = SKAction.fadeIn(withDuration: 0.3)
        coinIcon.run(SKAction.sequence([delay, fadeIn]))
        coinLabel.run(SKAction.sequence([delay, fadeIn]))
    }

    // MARK: - Buttons

    private func composeNavigationButtons() {
        let nextBtn = ReliquaryButtonNode(
            inscription: "Next Level",
            extent: CGSize(width: 220, height: 52),
            zenithHue: ChromaticPalette.verdantMalachite,
            nadirHue: ChromaticPalette.celestialTeal,
            fontSize: 18,
            emblemAsset: "btn_next_level"
        ) { [weak self] in
            guard let self = self else { return }
            RealmTransitionArbiter.sovereign.translocateToArena(echelon: self.concludedEchelon + 1)
        }
        nextBtn.position = CGPoint(x: 0, y: -size.height * 0.26)
        nextBtn.zPosition = 10
        addChild(nextBtn)

        let lobbyBtn = ReliquaryButtonNode(
            inscription: "Main Menu",
            extent: CGSize(width: 220, height: 46),
            zenithHue: ChromaticPalette.glacialAzure,
            nadirHue: ChromaticPalette.seraphicLavender,
            fontSize: 16
        ) {
            RealmTransitionArbiter.sovereign.translocateToLobby()
        }
        lobbyBtn.position = CGPoint(x: 0, y: -size.height * 0.34)
        lobbyBtn.zPosition = 10
        addChild(lobbyBtn)

        nextBtn.alpha = 0
        lobbyBtn.alpha = 0
        nextBtn.run(SKAction.sequence([SKAction.wait(forDuration: 1.0), SKAction.fadeIn(withDuration: 0.3)]))
        lobbyBtn.run(SKAction.sequence([SKAction.wait(forDuration: 1.1), SKAction.fadeIn(withDuration: 0.3)]))
    }

    // MARK: - Confetti

    private func composeConfettiParticles() {
        let confettiColors: [UIColor] = [
            ChromaticPalette.luminescentAmber,
            ChromaticPalette.effervescentCoral,
            ChromaticPalette.verdantMalachite,
            ChromaticPalette.glacialAzure,
            ChromaticPalette.duskRosePetal,
            ChromaticPalette.prismaticViolet
        ]

        for _ in 0..<30 {
            let confetti = SKShapeNode(rectOf: CGSize(width: CGFloat.random(in: 4...8),
                                                       height: CGFloat.random(in: 8...16)),
                                       cornerRadius: 2)
            confetti.fillColor = confettiColors.randomElement()!
            confetti.strokeColor = .clear
            confetti.position = CGPoint(
                x: CGFloat.random(in: -size.width/2...size.width/2),
                y: size.height/2 + 20
            )
            confetti.zPosition = 50
            confetti.zRotation = CGFloat.random(in: 0...CGFloat.pi * 2)
            addChild(confetti)

            let fallDuration = Double.random(in: 2.0...4.0)
            let fall = SKAction.moveBy(x: CGFloat.random(in: -60...60),
                                        y: -(size.height + 40),
                                        duration: fallDuration)
            let rotate = SKAction.rotate(byAngle: CGFloat.random(in: -4...4), duration: fallDuration)
            let fade = SKAction.fadeOut(withDuration: fallDuration * 0.8)
            let group = SKAction.group([fall, rotate, fade])
            let delay = SKAction.wait(forDuration: Double.random(in: 0...1.5))
            confetti.run(SKAction.sequence([delay, group, SKAction.removeFromParent()]))
        }
    }
}
