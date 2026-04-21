import SpriteKit

extension SKSpriteNode {
    static func fabricateBackdrop(chromaticSize: CGSize,
                                  zenith: UIColor,
                                  nadir: UIColor) -> SKSpriteNode {
        let tex = ChromaticPalette.fabricateGradientTexture(magnitude: chromaticSize,
                                                           zenithHue: zenith,
                                                           nadirHue: nadir)
        let node = SKSpriteNode(texture: tex, size: chromaticSize)
        node.zPosition = -100
        return node
    }
}

extension SKLabelNode {
    static func conjureLabel(inscription: String,
                             fontSize: CGFloat,
                             hue: UIColor = ChromaticPalette.obsidianDepth,
                             bold: Bool = false) -> SKLabelNode {
        let label = SKLabelNode()
        label.text = inscription
        label.fontSize = fontSize
        label.fontColor = hue
        label.fontName = bold ? "AvenirNext-Bold" : "AvenirNext-Medium"
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        return label
    }
}

extension SKNode {
    func enactPulseAnimation(magnitude: CGFloat = 1.15, cadence: TimeInterval = 0.8) {
        let expand = SKAction.scale(to: magnitude, duration: cadence / 2)
        expand.timingMode = .easeInEaseOut
        let contract = SKAction.scale(to: 1.0, duration: cadence / 2)
        contract.timingMode = .easeInEaseOut
        run(SKAction.repeatForever(SKAction.sequence([expand, contract])))
    }

    func enactBounceEntrance(from: CGFloat = 0.0, duration: TimeInterval = 0.4) {
        let originalScale = xScale
        setScale(from)
        let spring = SKAction.scale(to: originalScale, duration: duration)
        spring.timingMode = .easeOut
        run(spring)
    }

    func enactFadeAndDismiss(duration: TimeInterval = 0.3, completion: (() -> Void)? = nil) {
        let fade = SKAction.fadeOut(withDuration: duration)
        let shrink = SKAction.scale(to: 0.5, duration: duration)
        let group = SKAction.group([fade, shrink])
        run(group) {
            self.removeFromParent()
            completion?()
        }
    }

    func enactShakeMotion(amplitude: CGFloat = 8, repetitions: Int = 3) {
        var actions: [SKAction] = []
        for _ in 0..<repetitions {
            actions.append(SKAction.moveBy(x: amplitude, y: 0, duration: 0.04))
            actions.append(SKAction.moveBy(x: -amplitude * 2, y: 0, duration: 0.04))
            actions.append(SKAction.moveBy(x: amplitude, y: 0, duration: 0.04))
        }
        run(SKAction.sequence(actions))
    }
}

extension SKShapeNode {
    static func fabricateRoundedPlinth(extent: CGSize,
                                       cornerArc: CGFloat,
                                       fillHue: UIColor,
                                       strokeHue: UIColor = .clear) -> SKShapeNode {
        let shape = SKShapeNode(rectOf: extent, cornerRadius: cornerArc)
        shape.fillColor = fillHue
        shape.strokeColor = strokeHue
        shape.lineWidth = strokeHue == .clear ? 0 : 1
        return shape
    }
}
