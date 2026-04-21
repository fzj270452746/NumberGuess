import SpriteKit

class GuidebookOverlayNode: SKNode {
    private let obscurationVeil: SKShapeNode
    private let plinthExtent: CGSize
    private var currentPageIndex: Int = 0
    private var currentPageContainer: SKNode?
    private let headingLabel: SKLabelNode
    private var pageIndicators: [SKShapeNode] = []
    private var prevButton: ReliquaryButtonNode!
    private var nextButton: ReliquaryButtonNode!
    private let canvasSize: CGSize
    private let totalPages = 4

    private struct PageInfo {
        let title: String
        let accentColor: UIColor
    }

    private let pages: [PageInfo] = [
        PageInfo(title: "How to Play", accentColor: ChromaticPalette.glacialAzure),
        PageInfo(title: "Hints", accentColor: ChromaticPalette.luminescentAmber),
        PageInfo(title: "Power-ups", accentColor: ChromaticPalette.prismaticViolet),
        PageInfo(title: "Scoring", accentColor: ChromaticPalette.verdantMalachite)
    ]

    init(canvasSize: CGSize) {
        self.canvasSize = canvasSize
        plinthExtent = CGSize(width: 305, height: canvasSize.height * 0.72)

        obscurationVeil = SKShapeNode(rectOf: canvasSize)
        obscurationVeil.fillColor = UIColor.black.withAlphaComponent(0.88)
        obscurationVeil.strokeColor = .clear
        obscurationVeil.zPosition = 500

        headingLabel = SKLabelNode()
        headingLabel.fontSize = 22
        headingLabel.fontColor = .white
        headingLabel.fontName = "AvenirNext-Bold"
        headingLabel.verticalAlignmentMode = .center
        headingLabel.horizontalAlignmentMode = .center
        headingLabel.position = CGPoint(x: 0, y: plinthExtent.height / 2 - 30)
        headingLabel.zPosition = 502

        super.init()
        zPosition = 500
        isUserInteractionEnabled = true

        addChild(obscurationVeil)
        assemblePlinth()
        assembleCloseButton()
        addChild(headingLabel)
        assembleNavigation()
        assemblePageIndicators()
        showPage(0, animated: false)
        performEntranceAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Framework Assembly

    private func assemblePlinth() {
        let gradTex = ChromaticPalette.fabricateGradientTexture(
            magnitude: plinthExtent,
            zenithHue: UIColor(white: 0.16, alpha: 1.0),
            nadirHue: UIColor(white: 0.10, alpha: 1.0)
        )
        let plinth = SKSpriteNode(texture: gradTex, size: plinthExtent)
        plinth.zPosition = 501

        let maskShape = SKShapeNode(rectOf: plinthExtent, cornerRadius: 20)
        maskShape.fillColor = .white
        maskShape.strokeColor = .clear
        let cropNode = SKCropNode()
        cropNode.maskNode = maskShape
        cropNode.addChild(plinth)
        cropNode.zPosition = 501
        addChild(cropNode)

        let border = SKShapeNode(rectOf: plinthExtent, cornerRadius: 20)
        border.fillColor = .clear
        border.strokeColor = UIColor.white.withAlphaComponent(0.2)
        border.lineWidth = 1
        border.zPosition = 503
        addChild(border)
    }

    private func assembleCloseButton() {
        let closeBtn = ReliquaryButtonNode(
            inscription: "✕",
            extent: CGSize(width: 32, height: 32),
            zenithHue: UIColor.white.withAlphaComponent(0.2),
            nadirHue: UIColor.white.withAlphaComponent(0.1),
            textHue: .white,
            fontSize: 14
        ) { [weak self] in
            self?.dismissGuidebook()
        }
        closeBtn.position = CGPoint(x: plinthExtent.width / 2 - 28, y: plinthExtent.height / 2 - 28)
        closeBtn.zPosition = 504
        addChild(closeBtn)
    }

    private func assembleNavigation() {
        let navY = -plinthExtent.height / 2 + 30

        prevButton = ReliquaryButtonNode(
            inscription: "‹ Prev",
            extent: CGSize(width: 78, height: 30),
            zenithHue: UIColor.white.withAlphaComponent(0.15),
            nadirHue: UIColor.white.withAlphaComponent(0.08),
            textHue: .white,
            fontSize: 13
        ) { [weak self] in
            self?.navigatePrev()
        }
        prevButton.position = CGPoint(x: -100, y: navY)
        prevButton.zPosition = 504
        addChild(prevButton)

        nextButton = ReliquaryButtonNode(
            inscription: "Next ›",
            extent: CGSize(width: 78, height: 30),
            zenithHue: ChromaticPalette.glacialAzure,
            nadirHue: ChromaticPalette.seraphicLavender,
            fontSize: 13
        ) { [weak self] in
            self?.navigateNext()
        }
        nextButton.position = CGPoint(x: 100, y: navY)
        nextButton.zPosition = 504
        addChild(nextButton)
    }

    private func assemblePageIndicators() {
        let navY = -plinthExtent.height / 2 + 30
        let spacing: CGFloat = 16
        let totalWidth = spacing * CGFloat(totalPages - 1)
        let startX = -totalWidth / 2

        for i in 0..<totalPages {
            let dot = SKShapeNode(circleOfRadius: 4)
            dot.fillColor = .white
            dot.strokeColor = .clear
            dot.alpha = i == 0 ? 1.0 : 0.3
            dot.position = CGPoint(x: startX + CGFloat(i) * spacing, y: navY)
            dot.zPosition = 504
            addChild(dot)
            pageIndicators.append(dot)
        }
    }

    // MARK: - Navigation

    private func navigatePrev() {
        guard currentPageIndex > 0 else { return }
        showPage(currentPageIndex - 1, animated: true, direction: -1)
    }

    private func navigateNext() {
        if currentPageIndex >= totalPages - 1 {
            dismissGuidebook()
        } else {
            showPage(currentPageIndex + 1, animated: true, direction: 1)
        }
    }

    private func showPage(_ index: Int, animated: Bool, direction: Int = 1) {
        let page = pages[index]
        headingLabel.text = page.title
        headingLabel.fontColor = page.accentColor

        if animated, let oldContainer = currentPageContainer {
            let slideOut = SKAction.moveBy(x: CGFloat(-direction) * 50, y: 0, duration: 0.18)
            let fadeOut = SKAction.fadeOut(withDuration: 0.18)
            oldContainer.run(SKAction.group([slideOut, fadeOut])) {
                oldContainer.removeFromParent()
            }
        } else {
            currentPageContainer?.removeFromParent()
        }

        let container = SKNode()
        container.zPosition = 502
        // Position container to center content vertically in the available space
        // Header is at top (height/2 - 30), navigation at bottom (-height/2 + 30)
        // Available space: height - 60 (30 top + 30 bottom)
        // Center the content between header and navigation
        let headerBottom = plinthExtent.height / 2 - 50  // Below the header
        let navTop = -plinthExtent.height / 2 + 60       // Above navigation
        let verticalOffset = (headerBottom + navTop) / 2

        if animated {
            container.position = CGPoint(x: CGFloat(direction) * 50, y: verticalOffset)
            container.alpha = 0
        } else {
            container.position = CGPoint(x: 0, y: verticalOffset)
        }
        addChild(container)
        currentPageContainer = container
        currentPageIndex = index

        let contentSize = CGSize(width: plinthExtent.width - 40, height: plinthExtent.height - 120)

        switch index {
        case 0: buildHowToPlayPage(container: container, contentSize: contentSize)
        case 1: buildHintsPage(container: container, contentSize: contentSize)
        case 2: buildPowerupsPage(container: container, contentSize: contentSize)
        case 3: buildScoringPage(container: container, contentSize: contentSize)
        default: break
        }

        if animated {
            let slideIn = SKAction.moveTo(x: 0, duration: 0.18)
            slideIn.timingMode = .easeOut
            let fadeIn = SKAction.fadeIn(withDuration: 0.18)
            let moveToFinal = SKAction.moveTo(y: verticalOffset, duration: 0.18)
            container.run(SKAction.group([slideIn, fadeIn, moveToFinal]))
        }

        updateNavigationState()
    }

    private func updateNavigationState() {
        for (i, dot) in pageIndicators.enumerated() {
            dot.run(SKAction.fadeAlpha(to: i == currentPageIndex ? 1.0 : 0.3, duration: 0.15))
        }

        prevButton.alpha = currentPageIndex > 0 ? 1.0 : 0.3
        prevButton.isUserInteractionEnabled = currentPageIndex > 0

        if currentPageIndex >= totalPages - 1 {
            nextButton.updateInscription("Done")
        } else {
            nextButton.updateInscription("Next ›")
        }
    }

    // MARK: - Page 1: How to Play

    private func buildHowToPlayPage(container: SKNode, contentSize: CGSize) {
        let desc = SKLabelNode()
        desc.text = "Guess the secret number within a given range.\nYou'll receive hints after each guess to guide you!"
        desc.fontSize = 14
        desc.fontColor = UIColor.white.withAlphaComponent(0.8)
        desc.fontName = "AvenirNext-Medium"
        desc.verticalAlignmentMode = .top
        desc.horizontalAlignmentMode = .center
        desc.preferredMaxLayoutWidth = contentSize.width
        desc.numberOfLines = 3
        desc.position = CGPoint(x: 0, y: 145)
        container.addChild(desc)

        addSeparator(y: 80, parent: container)

        let levelsTitle = makeSubheading("Levels", color: .white, y: 60, parent: container)
        _ = levelsTitle

        addIconTextRow(icon: "icon_level", text: "Start at range 1–10, gets harder each level",
                       y: 28, parent: container)
        addIconTextRow(icon: "icon_attempts", text: "Limited attempts — use them wisely!",
                       y: -4, parent: container)

        addSeparator(y: -40, parent: container)

        let coinsTitle = makeSubheading("Coins & Streaks", color: ChromaticPalette.luminescentAmber, y: -58, parent: container)
        _ = coinsTitle

        addIconTextRow(icon: "icon_coin", text: "Earn coins for correct guesses",
                       y: -90, parent: container)
        addIconTextRow(icon: "icon_combo", text: "Build win streaks for bonus multipliers",
                       y: -122, parent: container)
    }

    // MARK: - Page 2: Hints

    private func buildHintsPage(container: SKNode, contentSize: CGSize) {
        let hints: [(icon: String, name: String, desc: String, color: UIColor)] = [
            ("icon_hint_high", "Too High!", "Your guess is above the target", ChromaticPalette.effervescentCoral),
            ("icon_hint_low", "Too Low!", "Your guess is below the target", ChromaticPalette.glacialAzure),
            ("icon_hint_close", "Getting Close!", "Within 10 of the target", ChromaticPalette.luminescentAmber),
            ("icon_hint_veryclose", "Almost There!", "Within 3 of the target", ChromaticPalette.zephyrMint),
            ("icon_hint_correct", "Correct!", "You found the number!", ChromaticPalette.verdantMalachite)
        ]

        for (i, hint) in hints.enumerated() {
            let y: CGFloat = 130 - CGFloat(i) * 58

            let icon = SKSpriteNode(imageNamed: hint.icon)
            icon.size = CGSize(width: 26, height: 26)
            icon.position = CGPoint(x: -115, y: y)
            container.addChild(icon)

            let name = SKLabelNode()
            name.text = hint.name
            name.fontSize = 15
            name.fontColor = hint.color
            name.fontName = "AvenirNext-Bold"
            name.verticalAlignmentMode = .center
            name.horizontalAlignmentMode = .left
            name.position = CGPoint(x: -90, y: y + 8)
            container.addChild(name)

            let desc = SKLabelNode()
            desc.text = hint.desc
            desc.fontSize = 11
            desc.fontColor = UIColor.white.withAlphaComponent(0.55)
            desc.fontName = "AvenirNext-Medium"
            desc.verticalAlignmentMode = .center
            desc.horizontalAlignmentMode = .left
            desc.position = CGPoint(x: -90, y: y - 10)
            container.addChild(desc)
        }

        let footer = SKLabelNode()
        footer.text = "Hints appear after each guess automatically"
        footer.fontSize = 11
        footer.fontColor = UIColor.white.withAlphaComponent(0.4)
        footer.fontName = "AvenirNext-MediumItalic"
        footer.verticalAlignmentMode = .center
        footer.horizontalAlignmentMode = .center
        footer.position = CGPoint(x: 0, y: -170)
        container.addChild(footer)
    }

    // MARK: - Page 3: Power-ups

    private func buildPowerupsPage(container: SKNode, contentSize: CGSize) {
        let items: [(icon: String, name: String, cost: String, desc: String)] = [
            ("icon_item_scan", "Range Scan", "50", "Narrow the search range by ~50%"),
            ("icon_item_oddeven", "Odd / Even", "50", "Reveal if target is odd or even"),
            ("icon_item_superhint", "Super Hint", "200", "Reveal a tight range around the target")
        ]

        for (i, item) in items.enumerated() {
            let y: CGFloat = 110 - CGFloat(i) * 98

            let card = SKShapeNode(rectOf: CGSize(width: 265, height: 82), cornerRadius: 14)
            card.fillColor = UIColor.white.withAlphaComponent(0.08)
            card.strokeColor = UIColor.white.withAlphaComponent(0.12)
            card.lineWidth = 1
            card.position = CGPoint(x: 0, y: y)
            container.addChild(card)

            let icon = SKSpriteNode(imageNamed: item.icon)
            icon.size = CGSize(width: 34, height: 34)
            icon.position = CGPoint(x: -100, y: y)
            container.addChild(icon)

            let name = SKLabelNode()
            name.text = item.name
            name.fontSize = 15
            name.fontColor = .white
            name.fontName = "AvenirNext-Bold"
            name.verticalAlignmentMode = .center
            name.horizontalAlignmentMode = .left
            name.position = CGPoint(x: -70, y: y + 14)
            container.addChild(name)

            let cost = SKLabelNode()
            cost.text = "\(item.cost) coins"
            cost.fontSize = 12
            cost.fontColor = ChromaticPalette.luminescentAmber
            cost.fontName = "AvenirNext-Bold"
            cost.verticalAlignmentMode = .center
            cost.horizontalAlignmentMode = .right
            cost.position = CGPoint(x: 120, y: y + 14)
            container.addChild(cost)

            let desc = SKLabelNode()
            desc.text = item.desc
            desc.fontSize = 11.5
            desc.fontColor = UIColor.white.withAlphaComponent(0.6)
            desc.fontName = "AvenirNext-Medium"
            desc.verticalAlignmentMode = .center
            desc.horizontalAlignmentMode = .left
            desc.position = CGPoint(x: -70, y: y - 12)
            container.addChild(desc)
        }

        let footer = SKLabelNode()
        footer.text = "Using power-ups will affect your rank!"
        footer.fontSize = 11
        footer.fontColor = ChromaticPalette.effervescentCoral.withAlphaComponent(0.8)
        footer.fontName = "AvenirNext-MediumItalic"
        footer.verticalAlignmentMode = .center
        footer.horizontalAlignmentMode = .center
        footer.position = CGPoint(x: 0, y: -170)
        container.addChild(footer)
    }

    // MARK: - Page 4: Scoring

    private func buildScoringPage(container: SKNode, contentSize: CGSize) {
        let formulaTitle = SKLabelNode()
        formulaTitle.text = "Your rank depends on:"
        formulaTitle.fontSize = 14
        formulaTitle.fontColor = UIColor.white.withAlphaComponent(0.85)
        formulaTitle.fontName = "AvenirNext-DemiBold"
        formulaTitle.verticalAlignmentMode = .center
        formulaTitle.horizontalAlignmentMode = .center
        formulaTitle.position = CGPoint(x: 0, y: 140)
        container.addChild(formulaTitle)

        let factors = [
            "• Attempts used vs. maximum allowed",
            "• Number of power-ups used"
        ]
        for (i, text) in factors.enumerated() {
            let label = SKLabelNode()
            label.text = text
            label.fontSize = 12
            label.fontColor = UIColor.white.withAlphaComponent(0.6)
            label.fontName = "AvenirNext-Medium"
            label.verticalAlignmentMode = .center
            label.horizontalAlignmentMode = .left
            label.position = CGPoint(x: -120, y: 112 - CGFloat(i) * 22)
            container.addChild(label)
        }

        addSeparator(y: 68, parent: container)

        let ranks: [(badge: String, name: String, desc: String, color: UIColor)] = [
            ("badge_rank_s", "S Rank — Excellent", "Score ≤ 0.3", ChromaticPalette.luminescentAmber),
            ("badge_rank_a", "A Rank — Good", "Score ≤ 0.5", ChromaticPalette.verdantMalachite),
            ("badge_rank_b", "B Rank — Average", "Score ≤ 0.75", ChromaticPalette.glacialAzure),
            ("badge_rank_c", "C Rank — Below Avg", "Score > 0.75", ChromaticPalette.effervescentCoral)
        ]

        for (i, rank) in ranks.enumerated() {
            let y: CGFloat = 35 - CGFloat(i) * 58

            let badge = SKSpriteNode(imageNamed: rank.badge)
            badge.size = CGSize(width: 36, height: 36)
            badge.position = CGPoint(x: -110, y: y)
            container.addChild(badge)

            let name = SKLabelNode()
            name.text = rank.name
            name.fontSize = 14
            name.fontColor = rank.color
            name.fontName = "AvenirNext-Bold"
            name.verticalAlignmentMode = .center
            name.horizontalAlignmentMode = .left
            name.position = CGPoint(x: -78, y: y + 8)
            container.addChild(name)

            let desc = SKLabelNode()
            desc.text = rank.desc
            desc.fontSize = 11
            desc.fontColor = UIColor.white.withAlphaComponent(0.5)
            desc.fontName = "AvenirNext-Medium"
            desc.verticalAlignmentMode = .center
            desc.horizontalAlignmentMode = .left
            desc.position = CGPoint(x: -78, y: y - 10)
            container.addChild(desc)
        }
    }

    // MARK: - Helpers

    private func addIconTextRow(icon: String, text: String, y: CGFloat, parent: SKNode) {
        let iconNode = SKSpriteNode(imageNamed: icon)
        iconNode.size = CGSize(width: 22, height: 22)
        iconNode.position = CGPoint(x: -115, y: y)
        parent.addChild(iconNode)

        let label = SKLabelNode()
        label.text = text
        label.fontSize = 12.5
        label.fontColor = UIColor.white.withAlphaComponent(0.7)
        label.fontName = "AvenirNext-Medium"
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .left
        label.position = CGPoint(x: -95, y: y)
        parent.addChild(label)
    }

    @discardableResult
    private func makeSubheading(_ text: String, color: UIColor, y: CGFloat, parent: SKNode) -> SKLabelNode {
        let label = SKLabelNode()
        label.text = text
        label.fontSize = 16
        label.fontColor = color
        label.fontName = "AvenirNext-Bold"
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .left
        label.position = CGPoint(x: -115, y: y)
        parent.addChild(label)
        return label
    }

    private func addSeparator(y: CGFloat, parent: SKNode) {
        let line = SKShapeNode(rectOf: CGSize(width: 240, height: 1))
        line.fillColor = UIColor.white.withAlphaComponent(0.15)
        line.strokeColor = .clear
        line.position = CGPoint(x: 0, y: y)
        parent.addChild(line)
    }

    // MARK: - Animations

    private func performEntranceAnimation() {
        obscurationVeil.alpha = 0
        obscurationVeil.run(SKAction.fadeAlpha(to: 1.0, duration: 0.2))

        children.filter({ $0 !== obscurationVeil }).forEach { node in
            node.setScale(0.3)
            node.alpha = 0
            let scaleUp = SKAction.scale(to: 1.0, duration: 0.35)
            scaleUp.timingMode = .easeOut
            let fadeIn = SKAction.fadeIn(withDuration: 0.25)
            node.run(SKAction.group([scaleUp, fadeIn]))
        }
    }

    func dismissGuidebook() {
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        let shrink = SKAction.scale(to: 0.8, duration: 0.2)
        run(SKAction.group([fadeOut, shrink])) {
            self.removeFromParent()
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        // Check if touch is outside the plinth (dialog area)
        let plinthFrame = CGRect(
            x: -plinthExtent.width / 2,
            y: -plinthExtent.height / 2,
            width: plinthExtent.width,
            height: plinthExtent.height
        )

        if plinthFrame.contains(location) {
            // Touch is inside the dialog, find and notify the touched node
            let touchedNodes = nodes(at: location)
            for node in touchedNodes {
                if node.isUserInteractionEnabled {
                    node.touchesBegan(touches, with: event)
                    return
                }
            }
        }
        // If outside or no interactive node found, consume the touch
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        let plinthFrame = CGRect(
            x: -plinthExtent.width / 2,
            y: -plinthExtent.height / 2,
            width: plinthExtent.width,
            height: plinthExtent.height
        )

        if plinthFrame.contains(location) {
            let touchedNodes = nodes(at: location)
            for node in touchedNodes {
                if node.isUserInteractionEnabled {
                    node.touchesEnded(touches, with: event)
                    return
                }
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        let touchedNodes = nodes(at: location)
        for node in touchedNodes {
            if node.isUserInteractionEnabled {
                node.touchesCancelled(touches, with: event)
                return
            }
        }
    }
}
