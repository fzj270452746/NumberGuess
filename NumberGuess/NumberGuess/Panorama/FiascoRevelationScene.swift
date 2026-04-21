import SpriteKit

class FiascoRevelationScene: SKScene {
    var concludedEchelon: Int = 1
    var clandestineAnswer: Int = 0

    private var backdropNode: SKSpriteNode!

    override func didMove(to view: SKView) {
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        CascadeStreakLedger.sentinel.registerFiasco()
        composeFiascoBackdrop()
        composeFiascoTitle()
        composeRevelationPanel()
        composeNavigationButtons()
        composeAmbientParticles()
    }

    // MARK: - Backdrop

    private func composeFiascoBackdrop() {
        let gradTexture = ChromaticPalette.fabricateGradientTexture(
            magnitude: size,
            zenithHue: UIColor(red: 0.12, green: 0.11, blue: 0.22, alpha: 1.0),
            nadirHue: UIColor(red: 0.05, green: 0.04, blue: 0.12, alpha: 1.0)
        )
        backdropNode = SKSpriteNode(texture: gradTexture, size: size)
        backdropNode.zPosition = -100
        addChild(backdropNode)

        let vignetteTexture = ChromaticPalette.fabricateRadialTexture(
            magnitude: size,
            coreHue: UIColor.clear,
            peripheryHue: UIColor.black.withAlphaComponent(0.5)
        )
        let vignetteNode = SKSpriteNode(texture: vignetteTexture, size: size)
        vignetteNode.zPosition = -99
        addChild(vignetteNode)
    }

    // MARK: - Title

    private func composeFiascoTitle() {
        let titleLabel = SKLabelNode()
        titleLabel.text = "Game Over"
        titleLabel.fontSize = ProportionCanon.calibratedFont(40)
        titleLabel.fontColor = ChromaticPalette.effervescentCoral
        titleLabel.fontName = "AvenirNext-Heavy"
        titleLabel.verticalAlignmentMode = .center
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.position = CGPoint(x: 0, y: size.height * 0.32)
        titleLabel.zPosition = 10
        addChild(titleLabel)

        titleLabel.setScale(0)
        let scaleUp = SKAction.scale(to: 1.1, duration: 0.4)
        scaleUp.timingMode = .easeOut
        let scaleNormal = SKAction.scale(to: 1.0, duration: 0.15)
        titleLabel.run(SKAction.sequence([scaleUp, scaleNormal]))

        let subtitleLabel = SKLabelNode()
        subtitleLabel.text = "Level \(concludedEchelon)"
        subtitleLabel.fontSize = ProportionCanon.calibratedFont(16)
        subtitleLabel.fontColor = UIColor.white.withAlphaComponent(0.7)
        subtitleLabel.fontName = "AvenirNext-Medium"
        subtitleLabel.verticalAlignmentMode = .center
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.position = CGPoint(x: 0, y: size.height * 0.32 - 32)
        subtitleLabel.zPosition = 10
        addChild(subtitleLabel)
        subtitleLabel.alpha = 0
        subtitleLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.3),
            SKAction.fadeIn(withDuration: 0.3)
        ]))
    }

    // MARK: - Revelation Panel

    private func composeRevelationPanel() {
        let panelWidth = size.width * 0.78
        let panelHeight: CGFloat = ProportionCanon.calibratedAltitude(180)
        let panelY = size.height * 0.08

        let panelBg = SKShapeNode.fabricateRoundedPlinth(
            extent: CGSize(width: panelWidth, height: panelHeight),
            cornerArc: 20,
            fillHue: UIColor.white.withAlphaComponent(0.08),
            strokeHue: UIColor.white.withAlphaComponent(0.12)
        )
        panelBg.position = CGPoint(x: 0, y: panelY)
        panelBg.zPosition = 5
        addChild(panelBg)

        panelBg.setScale(0)
        panelBg.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.3),
            SKAction.scale(to: 1.0, duration: 0.35)
        ]))

        let hintLabel = SKLabelNode()
        hintLabel.text = "The answer was"
        hintLabel.fontSize = ProportionCanon.calibratedFont(15)
        hintLabel.fontColor = UIColor.white.withAlphaComponent(0.6)
        hintLabel.fontName = "AvenirNext-Medium"
        hintLabel.verticalAlignmentMode = .center
        hintLabel.horizontalAlignmentMode = .center
        hintLabel.position = CGPoint(x: 0, y: 36)
        hintLabel.zPosition = 1
        panelBg.addChild(hintLabel)

        let answerLabel = SKLabelNode()
        answerLabel.text = "\(clandestineAnswer)"
        answerLabel.fontSize = ProportionCanon.calibratedFont(56)
        answerLabel.fontColor = ChromaticPalette.luminescentAmber
        answerLabel.fontName = "AvenirNext-Heavy"
        answerLabel.verticalAlignmentMode = .center
        answerLabel.horizontalAlignmentMode = .center
        answerLabel.position = CGPoint(x: 0, y: -8)
        answerLabel.zPosition = 1
        panelBg.addChild(answerLabel)

        let streakLabel = SKLabelNode()
        streakLabel.text = "Streak reset to 0"
        streakLabel.fontSize = ProportionCanon.calibratedFont(13)
        streakLabel.fontColor = ChromaticPalette.effervescentCoral.withAlphaComponent(0.8)
        streakLabel.fontName = "AvenirNext-DemiBold"
        streakLabel.verticalAlignmentMode = .center
        streakLabel.horizontalAlignmentMode = .center
        streakLabel.position = CGPoint(x: 0, y: -52)
        streakLabel.zPosition = 1
        panelBg.addChild(streakLabel)
    }

    // MARK: - Navigation Buttons

    private func composeNavigationButtons() {
        let buttonWidth = size.width * 0.6
        let buttonExtent = CGSize(width: buttonWidth, height: ProportionCanon.calibratedAltitude(48))

        let retryButton = ReliquaryButtonNode(
            inscription: "Retry Level",
            extent: buttonExtent,
            zenithHue: ChromaticPalette.effervescentCoral,
            nadirHue: ChromaticPalette.duskRosePetal,
            textHue: .white,
            fontSize: ProportionCanon.calibratedFont(17),
            onActivation: { [weak self] in
                guard let self = self else { return }
                RealmTransitionArbiter.sovereign.translocateToArena(echelon: self.concludedEchelon)
            }
        )
        retryButton.position = CGPoint(x: 0, y: -size.height * 0.18)
        retryButton.zPosition = 10
        addChild(retryButton)

        retryButton.setScale(0)
        retryButton.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.3)
        ]))

        let lobbyButton = ReliquaryButtonNode(
            inscription: "Main Menu",
            extent: buttonExtent,
            zenithHue: UIColor.white.withAlphaComponent(0.2),
            nadirHue: UIColor.white.withAlphaComponent(0.1),
            textHue: .white,
            fontSize: ProportionCanon.calibratedFont(17),
            onActivation: {
                RealmTransitionArbiter.sovereign.translocateToLobby()
            }
        )
        lobbyButton.position = CGPoint(x: 0, y: -size.height * 0.18 - buttonExtent.height - 16)
        lobbyButton.zPosition = 10
        addChild(lobbyButton)

        lobbyButton.setScale(0)
        lobbyButton.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.6),
            SKAction.scale(to: 1.0, duration: 0.3)
        ]))
    }

    // MARK: - Ambient Particles

    private func composeAmbientParticles() {
        let particleColors: [UIColor] = [
            ChromaticPalette.effervescentCoral.withAlphaComponent(0.3),
            ChromaticPalette.duskRosePetal.withAlphaComponent(0.25),
            UIColor.white.withAlphaComponent(0.1)
        ]

        for _ in 0..<15 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...5))
            particle.fillColor = particleColors.randomElement()!
            particle.strokeColor = .clear
            particle.position = CGPoint(
                x: CGFloat.random(in: -size.width/2...size.width/2),
                y: CGFloat.random(in: -size.height/2...size.height/2)
            )
            particle.alpha = 0
            particle.zPosition = 1
            addChild(particle)

            let duration = Double.random(in: 3.0...6.0)
            let fadeIn = SKAction.fadeAlpha(to: CGFloat.random(in: 0.2...0.5), duration: duration * 0.3)
            let drift = SKAction.moveBy(
                x: CGFloat.random(in: -30...30),
                y: CGFloat.random(in: 20...60),
                duration: duration
            )
            let fadeOut = SKAction.fadeOut(withDuration: duration * 0.3)
            let sequence = SKAction.sequence([
                SKAction.wait(forDuration: Double.random(in: 0...2.0)),
                SKAction.group([fadeIn, drift]),
                fadeOut,
                SKAction.removeFromParent()
            ])
            particle.run(sequence)
        }
    }
}
