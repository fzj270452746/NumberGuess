import SpriteKit

class EnigmaArenaScene: SKScene, CipherDialPadDelegate {
    var currentEchelon: Int = 1

    private var arcanaEngine: ArcanaForgeEngine!
    private var catalystClerk: CatalystInventoryClerk!
    private var backdropNode: SKSpriteNode!
    private var vantageHUD: VantageOverlayNode!
    private var spectrumGauge: SpectrumGaugeBarNode!
    private var cipherDialPad: CipherDialPadNode!
    private var conjectureDisplay: SKLabelNode!
    private var oracleHintLabel: SKLabelNode!
    private var attemptsLabel: SKLabelNode!
    private var rangeLabel: SKLabelNode!
    private var inputBuffer: String = ""
    private var catalystButtonNodes: [SKNode] = []
    private var hintHistoryNodes: [SKNode] = []

    override func didMove(to view: SKView) {
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        arcanaEngine = ArcanaForgeEngine(echelon: currentEchelon)
        catalystClerk = CatalystInventoryClerk()
        composeBackdropCanvas()
        composeVantageHUD()
        composeExitButton()
        composeConjectureDisplay()
        composeOracleHintArea()
        composeSpectrumGauge()
        composeAttemptsIndicator()
        composeCatalystBar()
        composeCipherDialPad()
        vantageHUD.commenceChronograph()
        refreshAllDisplays()
    }

    // MARK: - Layout Composition

    private func composeBackdropCanvas() {
        backdropNode = SKSpriteNode.fabricateBackdrop(
            chromaticSize: size,
            zenith: ChromaticPalette.seraphicLavender,
            nadir: ChromaticPalette.glacialAzure
        )
        addChild(backdropNode)
    }

    private func composeVantageHUD() {
        vantageHUD = VantageOverlayNode(canvasWidth: size.width)
        vantageHUD.position = CGPoint(x: 0, y: size.height / 2 - 65)
        vantageHUD.zPosition = 100
        addChild(vantageHUD)
    }

    private func composeExitButton() {
        let exitBtn = ReliquaryButtonNode(
            inscription: "✕",
            extent: CGSize(width: 38, height: 38),
            zenithHue: UIColor.white.withAlphaComponent(0.25),
            nadirHue: UIColor.white.withAlphaComponent(0.15),
            textHue: .white,
            fontSize: 16
        ) { [weak self] in
            self?.promptExitConfirmation()
        }
        exitBtn.position = CGPoint(x: -120, y: 220)
        exitBtn.zPosition = 110
        addChild(exitBtn)
    }

    private func composeConjectureDisplay() {
        let displayY: CGFloat = 220
        let displayBg = SKShapeNode(rectOf: CGSize(width: size.width * 0.52, height: 48), cornerRadius: 14)
        displayBg.fillColor = UIColor.white.withAlphaComponent(0.2)
        displayBg.strokeColor = UIColor.white.withAlphaComponent(0.4)
        displayBg.lineWidth = 1
        displayBg.position = CGPoint(x: 12, y: displayY)
        displayBg.zPosition = 10
        addChild(displayBg)

        conjectureDisplay = SKLabelNode()
        conjectureDisplay.text = "?"
        conjectureDisplay.fontSize = 34
        conjectureDisplay.fontColor = .white
        conjectureDisplay.fontName = "AvenirNext-Heavy"
        conjectureDisplay.verticalAlignmentMode = .center
        conjectureDisplay.horizontalAlignmentMode = .center
        conjectureDisplay.position = CGPoint(x: 12, y: displayY)
        conjectureDisplay.zPosition = 11
        addChild(conjectureDisplay)
    }

    private func composeOracleHintArea() {
        let hintY: CGFloat = 175

        oracleHintLabel = SKLabelNode()
        oracleHintLabel.text = ""
        oracleHintLabel.fontSize = 16
        oracleHintLabel.fontColor = .white
        oracleHintLabel.fontName = "AvenirNext-DemiBold"
        oracleHintLabel.verticalAlignmentMode = .center
        oracleHintLabel.horizontalAlignmentMode = .center
        oracleHintLabel.position = CGPoint(x: 0, y: hintY)
        oracleHintLabel.zPosition = 11
        addChild(oracleHintLabel)
    }

    private func composeSpectrumGauge() {
        let gaugeY: CGFloat = 130
        let gaugeWidth = size.width * 0.75
        spectrumGauge = SpectrumGaugeBarNode(width: gaugeWidth, height: 14)
        spectrumGauge.position = CGPoint(x: 0, y: gaugeY)
        spectrumGauge.zPosition = 10
        addChild(spectrumGauge)

        rangeLabel = SKLabelNode()
        rangeLabel.fontSize = 12
        rangeLabel.fontColor = UIColor.white.withAlphaComponent(0.7)
        rangeLabel.fontName = "AvenirNext-Medium"
        rangeLabel.verticalAlignmentMode = .center
        rangeLabel.horizontalAlignmentMode = .center
        rangeLabel.position = CGPoint(x: 0, y: gaugeY - 22)
        rangeLabel.zPosition = 10
        addChild(rangeLabel)
    }

    private func composeAttemptsIndicator() {
        let attemptsY: CGFloat = 88
        let attemptsIcon = SKSpriteNode(imageNamed: "icon_attempts")
        attemptsIcon.size = CGSize(width: 18, height: 18)
        attemptsIcon.position = CGPoint(x: -120, y: attemptsY)
        attemptsIcon.zPosition = 10
        addChild(attemptsIcon)

        attemptsLabel = SKLabelNode()
        attemptsLabel.fontSize = 13
        attemptsLabel.fontColor = .white
        attemptsLabel.fontName = "AvenirNext-Bold"
        attemptsLabel.verticalAlignmentMode = .center
        attemptsLabel.horizontalAlignmentMode = .left
        attemptsLabel.position = CGPoint(x: -106, y: attemptsY)
        attemptsLabel.zPosition = 10
        addChild(attemptsLabel)
    }

    private func composeCatalystBar() {
        let catalystY: CGFloat = 45
        let artifacts = CatalystArtifact.allCases
        let btnSize: CGFloat = 48
        let spacing: CGFloat = 14
        let totalWidth = CGFloat(artifacts.count) * btnSize + CGFloat(artifacts.count - 1) * spacing
        let startX = -totalWidth / 2 + btnSize / 2

        for (index, artifact) in artifacts.enumerated() {
            let container = SKNode()
            container.position = CGPoint(x: startX + CGFloat(index) * (btnSize + spacing),
                                          y: catalystY)
            container.zPosition = 10
            container.name = "catalyst_\(artifact.rawValue)"
            container.isUserInteractionEnabled = false

            let bg = SKShapeNode(rectOf: CGSize(width: btnSize, height: btnSize), cornerRadius: 12)
            bg.fillColor = UIColor.white.withAlphaComponent(0.2)
            bg.strokeColor = UIColor.white.withAlphaComponent(0.4)
            bg.lineWidth = 1
            container.addChild(bg)

            let icon = SKSpriteNode(imageNamed: artifact.correspondingAsset)
            icon.size = CGSize(width: btnSize * 0.55, height: btnSize * 0.55)
            icon.position = CGPoint(x: 0, y: 5)
            container.addChild(icon)

            let costLabel = SKLabelNode()
            costLabel.text = "\(artifact.expenditureCost)"
            costLabel.fontSize = 9
            costLabel.fontColor = ChromaticPalette.luminescentAmber
            costLabel.fontName = "AvenirNext-Bold"
            costLabel.verticalAlignmentMode = .center
            costLabel.horizontalAlignmentMode = .center
            costLabel.position = CGPoint(x: 0, y: -btnSize * 0.3)
            container.addChild(costLabel)

            addChild(container)
            catalystButtonNodes.append(container)
        }
    }

    private func composeCipherDialPad() {
        let padWidth = size.width * 0.88
        cipherDialPad = CipherDialPadNode(availableWidth: padWidth)
        cipherDialPad.adjutant = self
        cipherDialPad.position = CGPoint(x: 0, y: -105)
        cipherDialPad.zPosition = 10
        addChild(cipherDialPad)
    }

    // MARK: - Refresh

    private func refreshAllDisplays() {
        let vault = PersistenceChamberlain.warden
        let streak = CascadeStreakLedger.sentinel
        vantageHUD.refreshVantageData(
            coinage: vault.retrieveCoinageBalance(),
            echelon: currentEchelon,
            streak: streak.consecutiveTriumphs
        )
        attemptsLabel.text = "\(arcanaEngine.remainingAttempts)/\(arcanaEngine.currentBlueprint.permittedAttempts)"
        rangeLabel.text = "Range: \(arcanaEngine.activeLowerBound) ~ \(arcanaEngine.activeUpperBound)"
        spectrumGauge.recalibrateGauge(
            lowerBound: arcanaEngine.activeLowerBound,
            upperBound: arcanaEngine.activeUpperBound,
            totalFloor: arcanaEngine.currentBlueprint.numericalFloor,
            totalCeiling: arcanaEngine.currentBlueprint.numericalCeiling
        )
    }

    // MARK: - CipherDialPadDelegate

    func dialPadDidCommitNumeral(_ numeral: String) {
        guard inputBuffer.count < 6 else { return }
        inputBuffer += numeral
        conjectureDisplay.text = inputBuffer
        conjectureDisplay.run(SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.05),
            SKAction.scale(to: 1.0, duration: 0.05)
        ]))
    }

    func dialPadDidRequestErasure() {
        guard !inputBuffer.isEmpty else { return }
        inputBuffer = String(inputBuffer.dropLast())
        conjectureDisplay.text = inputBuffer.isEmpty ? "?" : inputBuffer
    }

    func dialPadDidConfirmEntry() {
        guard let hypothesis = Int(inputBuffer), !arcanaEngine.isSessionConcluded else { return }

        let blueprint = arcanaEngine.currentBlueprint
        guard hypothesis >= blueprint.numericalFloor && hypothesis <= blueprint.numericalCeiling else {
            displayTransientWarning("Enter \(blueprint.numericalFloor)~\(blueprint.numericalCeiling)")
            return
        }

        let proclamation = arcanaEngine.adjudicateConjecture(hypothesis)
        presentOracleProclamation(proclamation, guess: hypothesis)
        inputBuffer = ""
        conjectureDisplay.text = "?"
        refreshAllDisplays()

        if proclamation == .bullseyeTriumph {
            handleVictoriousConclusion()
        } else if arcanaEngine.isSessionConcluded {
            handleFiascoConclusion()
        }
    }

    // MARK: - Oracle Hint Presentation

    private func presentOracleProclamation(_ proclamation: OracleProclamation, guess: Int) {
        oracleHintLabel.text = proclamation.inscriptionText

        let hintColor: UIColor
        switch proclamation {
        case .excessiveAscent:     hintColor = ChromaticPalette.effervescentCoral
        case .deficientDescent:    hintColor = ChromaticPalette.glacialAzure
        case .proximateVicinity:   hintColor = ChromaticPalette.luminescentAmber
        case .imminentConvergence: hintColor = ChromaticPalette.zephyrMint
        case .bullseyeTriumph:     hintColor = ChromaticPalette.verdantMalachite
        }
        oracleHintLabel.fontColor = hintColor

        oracleHintLabel.run(SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.1)
        ]))

        spectrumGauge.animateGuessPosition(
            guess: guess,
            totalFloor: arcanaEngine.currentBlueprint.numericalFloor,
            totalCeiling: arcanaEngine.currentBlueprint.numericalCeiling
        )

        appendHintHistoryEntry(proclamation: proclamation, guess: guess)
    }

    private func appendHintHistoryEntry(proclamation: OracleProclamation, guess: Int) {
        let maxVisible = 5
        if hintHistoryNodes.count >= maxVisible {
            let oldest = hintHistoryNodes.removeFirst()
            oldest.enactFadeAndDismiss(duration: 0.2)
        }

        let entryWidth: CGFloat = 52
        let entryHeight: CGFloat = 24
        let spacing: CGFloat = 6
        let historyY: CGFloat = 152

        let entry = SKNode()
        let bg = SKShapeNode(rectOf: CGSize(width: entryWidth, height: entryHeight), cornerRadius: 12)
        bg.fillColor = UIColor.white.withAlphaComponent(0.18)
        bg.strokeColor = .clear
        entry.addChild(bg)

        let label = SKLabelNode()
        label.text = "\(guess)"
        label.fontSize = 11
        label.fontColor = .white
        label.fontName = "AvenirNext-DemiBold"
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        entry.addChild(label)

        entry.zPosition = 10
        entry.alpha = 0
        addChild(entry)
        entry.run(SKAction.fadeIn(withDuration: 0.2))
        hintHistoryNodes.append(entry)

        let count = CGFloat(hintHistoryNodes.count)
        let totalWidth = count * entryWidth + (count - 1) * spacing
        let startX = -totalWidth / 2 + entryWidth / 2

        for (i, node) in hintHistoryNodes.enumerated() {
            let targetX = startX + CGFloat(i) * (entryWidth + spacing)
            node.run(SKAction.move(to: CGPoint(x: targetX, y: historyY), duration: 0.2))
        }
    }

    // MARK: - Catalyst Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)

        for (index, node) in catalystButtonNodes.enumerated() {
            if node.contains(loc) {
                let artifact = CatalystArtifact.allCases[index]
                activateCatalystArtifact(artifact)
                return
            }
        }
    }

    private func activateCatalystArtifact(_ artifact: CatalystArtifact) {
        guard !arcanaEngine.isSessionConcluded else { return }

        let vault = PersistenceChamberlain.warden
        guard vault.retrieveCoinageBalance() >= artifact.expenditureCost else {
            displayTransientWarning("Not enough coins!")
            return
        }

        if artifact == .parityDivination && arcanaEngine.parityRevealed {
            displayTransientWarning("Already revealed!")
            return
        }

        let banner = EphemeralBannerNode(
            canvasSize: size,
            heading: artifact.denominationLabel,
            narrative: "\(artifact.synopsisText)\nCost: \(artifact.expenditureCost) coins",
            buttonConfigs: [
                (title: "Use", action: { [weak self] in
                    self?.executeCatalystPurchase(artifact)
                }),
                (title: "Cancel", action: {})
            ]
        )
        addChild(banner)
    }

    private func executeCatalystPurchase(_ artifact: CatalystArtifact) {
        guard let outcome = catalystClerk.procureArtifact(artifact, engine: arcanaEngine) else { return }
        displayTransientWarning(outcome.displayInscription)
        refreshAllDisplays()
    }

    // MARK: - Transient Warning

    private func promptExitConfirmation() {
        vantageHUD.ceaseChronograph()
        let banner = EphemeralBannerNode(
            canvasSize: size,
            heading: "Exit Game",
            narrative: "Are you sure you want to quit?\nProgress will be lost.",
            buttonConfigs: [
                (title: "Quit", action: {
                    RealmTransitionArbiter.sovereign.translocateToLobby()
                }),
                (title: "Cancel", action: { [weak self] in
                    self?.vantageHUD.commenceChronograph()
                })
            ]
        )
        addChild(banner)
    }

    private func displayTransientWarning(_ message: String) {
        let warningBg = SKShapeNode(rectOf: CGSize(width: size.width * 0.7, height: 36), cornerRadius: 18)
        warningBg.fillColor = UIColor.black.withAlphaComponent(0.6)
        warningBg.strokeColor = .clear
        warningBg.position = CGPoint(x: 0, y: 0)
        warningBg.zPosition = 200

        let warningLabel = SKLabelNode()
        warningLabel.text = message
        warningLabel.fontSize = 14
        warningLabel.fontColor = .white
        warningLabel.fontName = "AvenirNext-DemiBold"
        warningLabel.verticalAlignmentMode = .center
        warningLabel.horizontalAlignmentMode = .center
        warningBg.addChild(warningLabel)

        addChild(warningBg)
        warningBg.run(SKAction.sequence([
            SKAction.wait(forDuration: 1.5),
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Conclusion Handlers

    private func handleVictoriousConclusion() {
        vantageHUD.ceaseChronograph()
        let vault = PersistenceChamberlain.warden
        let streak = CascadeStreakLedger.sentinel

        let tally = MeritTallyEngine.synthesizeTally(
            attemptsExpended: arcanaEngine.expendedAttempts,
            maxAttempts: arcanaEngine.currentBlueprint.permittedAttempts,
            catalystsUsed: arcanaEngine.catalystsDeployed,
            echelon: currentEchelon
        )

        vault.depositCoinage(tally.coins)
        vault.accrueMerit(tally.points)
        vault.advanceEchelon(currentEchelon)
        vault.incrementVictories()
        streak.registerTriumph()

        run(SKAction.wait(forDuration: 1.0)) { [weak self] in
            guard let self = self else { return }
            RealmTransitionArbiter.sovereign.translocateToTriumph(
                echelon: self.currentEchelon,
                meritTally: tally.points,
                coinsEarned: tally.coins,
                verdictRank: tally.rank,
                attemptsExpended: self.arcanaEngine.expendedAttempts,
                maxAttempts: self.arcanaEngine.currentBlueprint.permittedAttempts
            )
        }
    }

    private func handleFiascoConclusion() {
        vantageHUD.ceaseChronograph()
        CascadeStreakLedger.sentinel.registerFiasco()

        run(SKAction.wait(forDuration: 1.0)) { [weak self] in
            guard let self = self else { return }
            RealmTransitionArbiter.sovereign.translocateToFiasco(
                echelon: self.currentEchelon,
                clandestineAnswer: self.arcanaEngine.clandestineNumeral
            )
        }
    }
}
