import SpriteKit

class SpectrumGaugeBarNode: SKNode {
    private let trackExtent: CGSize
    private let trackNode: SKShapeNode
    private let fillNode: SKSpriteNode
    private let fillCrop: SKCropNode
    private let lowerLabel: SKLabelNode
    private let upperLabel: SKLabelNode
    private let markerNode: SKShapeNode
    private var currentLower: Int = 1
    private var currentUpper: Int = 100

    init(width: CGFloat, height: CGFloat = 20) {
        self.trackExtent = CGSize(width: width, height: height)

        trackNode = SKShapeNode(rectOf: trackExtent, cornerRadius: height / 2)
        trackNode.fillColor = UIColor.white.withAlphaComponent(0.3)
        trackNode.strokeColor = UIColor.white.withAlphaComponent(0.5)
        trackNode.lineWidth = 1

        let gradTex = ChromaticPalette.fabricateGradientTexture(
            magnitude: CGSize(width: width, height: height),
            zenithHue: ChromaticPalette.celestialTeal,
            nadirHue: ChromaticPalette.glacialAzure
        )
        fillNode = SKSpriteNode(texture: gradTex, size: trackExtent)

        let fillMask = SKShapeNode(rectOf: trackExtent, cornerRadius: height / 2)
        fillMask.fillColor = .white
        fillMask.strokeColor = .clear
        fillCrop = SKCropNode()
        fillCrop.maskNode = fillMask
        fillCrop.addChild(fillNode)

        lowerLabel = SKLabelNode()
        lowerLabel.fontSize = 14
        lowerLabel.fontColor = .white
        lowerLabel.fontName = "AvenirNext-DemiBold"
        lowerLabel.verticalAlignmentMode = .center
        lowerLabel.horizontalAlignmentMode = .left
        lowerLabel.position = CGPoint(x: -width / 2, y: -height - 8)

        upperLabel = SKLabelNode()
        upperLabel.fontSize = 14
        upperLabel.fontColor = .white
        upperLabel.fontName = "AvenirNext-DemiBold"
        upperLabel.verticalAlignmentMode = .center
        upperLabel.horizontalAlignmentMode = .right
        upperLabel.position = CGPoint(x: width / 2, y: -height - 8)

        markerNode = SKShapeNode(circleOfRadius: height / 2 + 3)
        markerNode.fillColor = .white
        markerNode.strokeColor = ChromaticPalette.glacialAzure
        markerNode.lineWidth = 2
        markerNode.zPosition = 2

        super.init()

        addChild(trackNode)
        addChild(fillCrop)
        addChild(lowerLabel)
        addChild(upperLabel)
        addChild(markerNode)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func recalibrateGauge(lowerBound: Int, upperBound: Int, totalFloor: Int, totalCeiling: Int) {
        currentLower = lowerBound
        currentUpper = upperBound
        lowerLabel.text = "\(lowerBound)"
        upperLabel.text = "\(upperBound)"

        let totalSpan = CGFloat(totalCeiling - totalFloor)
        guard totalSpan > 0 else { return }

        let leftRatio = CGFloat(lowerBound - totalFloor) / totalSpan
        let rightRatio = CGFloat(upperBound - totalFloor) / totalSpan
        let fillWidth = (rightRatio - leftRatio) * trackExtent.width
        let fillCenterX = (leftRatio + rightRatio) / 2 * trackExtent.width - trackExtent.width / 2

        let resize = SKAction.resize(toWidth: max(fillWidth, 4), duration: 0.3)
        let move = SKAction.moveTo(x: fillCenterX, duration: 0.3)
        fillNode.run(SKAction.group([resize, move]))

        let markerX = fillCenterX
        markerNode.run(SKAction.moveTo(x: markerX, duration: 0.3))
    }

    func animateGuessPosition(guess: Int, totalFloor: Int, totalCeiling: Int) {
        let totalSpan = CGFloat(totalCeiling - totalFloor)
        guard totalSpan > 0 else { return }
        let ratio = CGFloat(guess - totalFloor) / totalSpan
        let x = ratio * trackExtent.width - trackExtent.width / 2
        markerNode.run(SKAction.moveTo(x: x, duration: 0.2))
    }
}
