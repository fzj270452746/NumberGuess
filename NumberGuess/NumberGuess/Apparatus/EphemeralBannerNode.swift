import SpriteKit

class EphemeralBannerNode: SKNode {
    private let obscurationVeil: SKShapeNode
    private let dialoguePlinth: SKSpriteNode
    private let headingLabel: SKLabelNode
    private let narrativeLabel: SKLabelNode
    private var actionButtons: [ReliquaryButtonNode] = []
    private let plinthExtent: CGSize

    init(canvasSize: CGSize,
         heading: String,
         narrative: String,
         buttonConfigs: [(title: String, action: () -> Void)]) {

        plinthExtent = CGSize(width: canvasSize.width * 0.65, height: canvasSize.height * 0.35)

        obscurationVeil = SKShapeNode(rectOf: canvasSize)
        obscurationVeil.fillColor = UIColor.black.withAlphaComponent(0.85)
        obscurationVeil.strokeColor = .clear
        obscurationVeil.zPosition = 500

        let gradTex = ChromaticPalette.fabricateGradientTexture(
            magnitude: plinthExtent,
            zenithHue: UIColor(white: 0.18, alpha: 1.0),
            nadirHue: UIColor(white: 0.12, alpha: 1.0)
        )
        dialoguePlinth = SKSpriteNode(texture: gradTex, size: plinthExtent)
        dialoguePlinth.zPosition = 501

        headingLabel = SKLabelNode()
        headingLabel.text = heading
        headingLabel.fontSize = 22
        headingLabel.fontColor = .white
        headingLabel.fontName = "AvenirNext-Bold"
        headingLabel.verticalAlignmentMode = .center
        headingLabel.horizontalAlignmentMode = .center
        headingLabel.position = CGPoint(x: 0, y: plinthExtent.height * 0.35)
        headingLabel.zPosition = 502

        narrativeLabel = SKLabelNode()
        narrativeLabel.text = narrative
        narrativeLabel.fontSize = 16
        narrativeLabel.fontColor = UIColor.white.withAlphaComponent(0.75)
        narrativeLabel.fontName = "AvenirNext-Medium"
        narrativeLabel.verticalAlignmentMode = .center
        narrativeLabel.horizontalAlignmentMode = .center
        narrativeLabel.preferredMaxLayoutWidth = plinthExtent.width - 40
        narrativeLabel.numberOfLines = 3
        narrativeLabel.position = CGPoint(x: 0, y: plinthExtent.height * 0.12)
        narrativeLabel.zPosition = 502

        super.init()
        zPosition = 500
        isUserInteractionEnabled = true

        addChild(obscurationVeil)

        let maskShape = SKShapeNode(rectOf: plinthExtent, cornerRadius: 20)
        maskShape.fillColor = .white
        maskShape.strokeColor = .clear
        let cropNode = SKCropNode()
        cropNode.maskNode = maskShape
        cropNode.addChild(dialoguePlinth)
        cropNode.zPosition = 501
        addChild(cropNode)

        let borderShape = SKShapeNode(rectOf: plinthExtent, cornerRadius: 20)
        borderShape.fillColor = .clear
        borderShape.strokeColor = UIColor.white.withAlphaComponent(0.5)
        borderShape.lineWidth = 1
        borderShape.zPosition = 503
        addChild(borderShape)

        addChild(headingLabel)
        addChild(narrativeLabel)

        let btnWidth = plinthExtent.width * 0.7
        let btnHeight: CGFloat = 44
        let btnSpacing: CGFloat = 12
        let totalBtnHeight = CGFloat(buttonConfigs.count) * btnHeight + CGFloat(buttonConfigs.count - 1) * btnSpacing
        let startY = -plinthExtent.height * 0.28 + totalBtnHeight / 2 - btnHeight / 2

        for (index, config) in buttonConfigs.enumerated() {
            let btn = ReliquaryButtonNode(
                inscription: config.title,
                extent: CGSize(width: btnWidth, height: btnHeight),
                zenithHue: index == 0 ? ChromaticPalette.glacialAzure : ChromaticPalette.effervescentCoral,
                nadirHue: index == 0 ? ChromaticPalette.seraphicLavender : ChromaticPalette.duskRosePetal,
                fontSize: 16
            ) { [weak self] in
                config.action()
                self?.dismissBanner()
            }
            btn.position = CGPoint(x: 0, y: startY - CGFloat(index) * (btnHeight + btnSpacing))
            btn.zPosition = 504
            addChild(btn)
            actionButtons.append(btn)
        }

        performEntranceAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func performEntranceAnimation() {
        dialoguePlinth.setScale(0.3)
        dialoguePlinth.alpha = 0
        obscurationVeil.alpha = 0

        let fadeVeil = SKAction.fadeAlpha(to: 1.0, duration: 0.2)
        obscurationVeil.run(fadeVeil)

        children.filter({ $0 !== obscurationVeil }).forEach { node in
            node.setScale(0.3)
            node.alpha = 0
            let scaleUp = SKAction.scale(to: 1.0, duration: 0.35)
            scaleUp.timingMode = .easeOut
            let fadeIn = SKAction.fadeIn(withDuration: 0.25)
            node.run(SKAction.group([scaleUp, fadeIn]))
        }
    }

    func dismissBanner() {
        let fadeOut = SKAction.fadeOut(withDuration: 0.2)
        let shrink = SKAction.scale(to: 0.8, duration: 0.2)
        run(SKAction.group([fadeOut, shrink])) {
            self.removeFromParent()
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        // consume touches to prevent pass-through
    }
}
