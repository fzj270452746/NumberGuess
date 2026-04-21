import SpriteKit

class InsigniaPlacardNode: SKNode {
    private let badgeSprite: SKSpriteNode
    private let rankLabel: SKLabelNode

    init(verdictRank: VerdictRank, placardSize: CGFloat = 100) {
        badgeSprite = SKSpriteNode(imageNamed: verdictRank.correspondingAsset)
        badgeSprite.size = CGSize(width: placardSize, height: placardSize)

        rankLabel = SKLabelNode()
        rankLabel.text = "Rank \(verdictRank.rawValue)"
        rankLabel.fontSize = 18
        rankLabel.fontColor = .white
        rankLabel.fontName = "AvenirNext-Bold"
        rankLabel.verticalAlignmentMode = .center
        rankLabel.horizontalAlignmentMode = .center
        rankLabel.isHidden = true
        rankLabel.position = CGPoint(x: 0, y: -placardSize / 2 - 16)

        super.init()

        addChild(badgeSprite)
        addChild(rankLabel)

        performRevealAnimation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func performRevealAnimation() {
        badgeSprite.setScale(0)
        badgeSprite.alpha = 0
        rankLabel.alpha = 0

        let scaleUp = SKAction.scale(to: 1.2, duration: 0.4)
        scaleUp.timingMode = .easeOut
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.15)
        let fadeIn = SKAction.fadeIn(withDuration: 0.3)

        badgeSprite.run(SKAction.sequence([
            SKAction.group([scaleUp, fadeIn]),
            scaleDown
        ]))

        rankLabel.run(SKAction.sequence([
            SKAction.wait(forDuration: 0.4),
            SKAction.fadeIn(withDuration: 0.3)
        ]))
    }
}
