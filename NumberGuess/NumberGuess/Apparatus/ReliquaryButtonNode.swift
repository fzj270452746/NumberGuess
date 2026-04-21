import SpriteKit

class ReliquaryButtonNode: SKNode {
    private let canvasPlinth: SKSpriteNode
    private let inscriptionLabel: SKLabelNode
    private var emblemSprite: SKSpriteNode?
    private let hapticTrigger: () -> Void
    private let plinthExtent: CGSize

    init(inscription: String,
         extent: CGSize = CGSize(width: 200, height: 50),
         zenithHue: UIColor = ChromaticPalette.glacialAzure,
         nadirHue: UIColor = ChromaticPalette.seraphicLavender,
         textHue: UIColor = .white,
         fontSize: CGFloat = 18,
         emblemAsset: String? = nil,
         onActivation: @escaping () -> Void) {
        self.plinthExtent = extent
        self.hapticTrigger = onActivation

        canvasPlinth = SKSpriteNode(
            texture: ChromaticPalette.fabricateGradientTexture(
                magnitude: extent,
                zenithHue: zenithHue,
                nadirHue: nadirHue
            ),
            size: extent
        )

        inscriptionLabel = SKLabelNode()
        inscriptionLabel.text = inscription
        inscriptionLabel.fontSize = fontSize
        inscriptionLabel.fontColor = textHue
        inscriptionLabel.fontName = "AvenirNext-Bold"
        inscriptionLabel.verticalAlignmentMode = .center
        inscriptionLabel.horizontalAlignmentMode = .center

        super.init()
        isUserInteractionEnabled = true

        let maskNode = SKShapeNode(rectOf: extent, cornerRadius: extent.height / 2)
        maskNode.fillColor = .white
        maskNode.strokeColor = .clear

        let cropNode = SKCropNode()
        cropNode.maskNode = maskNode
        cropNode.addChild(canvasPlinth)
        addChild(cropNode)

        let shadowNode = SKShapeNode(rectOf: CGSize(width: extent.width, height: extent.height),
                                     cornerRadius: extent.height / 2)
        shadowNode.fillColor = UIColor.black.withAlphaComponent(0.15)
        shadowNode.strokeColor = .clear
        shadowNode.position = CGPoint(x: 0, y: -3)
        shadowNode.zPosition = -1
        addChild(shadowNode)

        if let asset = emblemAsset {
            let iconSize = extent.height * 0.5
            emblemSprite = SKSpriteNode(imageNamed: asset)
            emblemSprite!.size = CGSize(width: iconSize, height: iconSize)
            emblemSprite!.position = CGPoint(x: -extent.width / 2 + iconSize, y: 0)
            addChild(emblemSprite!)
            inscriptionLabel.position = CGPoint(x: iconSize / 2, y: 0)
        } else {
            inscriptionLabel.position = .zero
        }
        addChild(inscriptionLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        run(SKAction.scale(to: 0.92, duration: 0.08))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        run(SKAction.scale(to: 1.0, duration: 0.08)) {
            self.hapticTrigger()
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        run(SKAction.scale(to: 1.0, duration: 0.08))
    }

    func updateInscription(_ text: String) {
        inscriptionLabel.text = text
    }
}
