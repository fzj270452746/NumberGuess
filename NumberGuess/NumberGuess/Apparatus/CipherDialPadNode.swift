import SpriteKit

protocol CipherDialPadDelegate: AnyObject {
    func dialPadDidCommitNumeral(_ numeral: String)
    func dialPadDidRequestErasure()
    func dialPadDidConfirmEntry()
}

class CipherDialPadNode: SKNode {
    weak var adjutant: CipherDialPadDelegate?
    private var keystoneNodes: [SKNode] = []
    private let gridColumns = 3
    private let keystoneExtent: CGSize
    private let keystoneSpacing: CGFloat = 10

    init(availableWidth: CGFloat) {
        let totalSpacing = keystoneSpacing * CGFloat(gridColumns - 1)
        let stoneWidth = (availableWidth - totalSpacing) / CGFloat(gridColumns)
        let stoneHeight = stoneWidth * 0.52
        self.keystoneExtent = CGSize(width: stoneWidth, height: stoneHeight)
        super.init()
        isUserInteractionEnabled = true
        assembleKeystoneGrid()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func assembleKeystoneGrid() {
        let glyphs = ["1","2","3","4","5","6","7","8","9","⌫","0","✓"]
        let totalWidth = CGFloat(gridColumns) * keystoneExtent.width + CGFloat(gridColumns - 1) * keystoneSpacing
        let startX = -totalWidth / 2 + keystoneExtent.width / 2

        for (index, glyph) in glyphs.enumerated() {
            let col = index % gridColumns
            let row = index / gridColumns

            let x = startX + CGFloat(col) * (keystoneExtent.width + keystoneSpacing)
            let y = -CGFloat(row) * (keystoneExtent.height + keystoneSpacing)

            let keystone = fabricateKeystone(glyph: glyph)
            keystone.position = CGPoint(x: x, y: y)
            keystone.name = "keystone_\(glyph)"
            addChild(keystone)
            keystoneNodes.append(keystone)
        }
    }

    private func fabricateKeystone(glyph: String) -> SKNode {
        let container = SKNode()
        container.isUserInteractionEnabled = false

        let zenith: UIColor
        let nadir: UIColor

        if glyph == "✓" {
            zenith = ChromaticPalette.verdantMalachite
            nadir = ChromaticPalette.celestialTeal
        } else if glyph == "⌫" {
            zenith = ChromaticPalette.effervescentCoral
            nadir = ChromaticPalette.duskRosePetal
        } else {
            zenith = UIColor.white.withAlphaComponent(0.95)
            nadir = UIColor.white.withAlphaComponent(0.85)
        }

        let bgTexture = ChromaticPalette.fabricateGradientTexture(
            magnitude: keystoneExtent, zenithHue: zenith, nadirHue: nadir)
        let bgSprite = SKSpriteNode(texture: bgTexture, size: keystoneExtent)

        let maskShape = SKShapeNode(rectOf: keystoneExtent, cornerRadius: 12)
        maskShape.fillColor = .white
        maskShape.strokeColor = .clear

        let crop = SKCropNode()
        crop.maskNode = maskShape
        crop.addChild(bgSprite)
        container.addChild(crop)

        let shadow = SKShapeNode(rectOf: keystoneExtent, cornerRadius: 12)
        shadow.fillColor = UIColor.black.withAlphaComponent(0.08)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -2)
        shadow.zPosition = -1
        container.addChild(shadow)

        let textColor: UIColor = (glyph == "✓" || glyph == "⌫") ? .white : ChromaticPalette.obsidianDepth
        let label = SKLabelNode(text: glyph)
        label.fontSize = keystoneExtent.height * 0.4
        label.fontColor = textColor
        label.fontName = "AvenirNext-DemiBold"
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 1
        container.addChild(label)

        return container
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        identifyAndAnimateKeystone(at: loc, pressed: true)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)
        identifyAndAnimateKeystone(at: loc, pressed: false)
        dispatchKeystoneAction(at: loc)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        keystoneNodes.forEach { $0.run(SKAction.scale(to: 1.0, duration: 0.06)) }
    }

    private func identifyAndAnimateKeystone(at point: CGPoint, pressed: Bool) {
        for keystone in keystoneNodes {
            let localPoint = convert(point, to: keystone)
            let halfW = keystoneExtent.width / 2
            let halfH = keystoneExtent.height / 2
            if localPoint.x >= -halfW && localPoint.x <= halfW &&
               localPoint.y >= -halfH && localPoint.y <= halfH {
                let scale: CGFloat = pressed ? 0.9 : 1.0
                keystone.run(SKAction.scale(to: scale, duration: 0.06))
                return
            }
        }
    }

    private func dispatchKeystoneAction(at point: CGPoint) {
        for keystone in keystoneNodes {
            let localPoint = convert(point, to: keystone)
            let halfW = keystoneExtent.width / 2
            let halfH = keystoneExtent.height / 2
            if localPoint.x >= -halfW && localPoint.x <= halfW &&
               localPoint.y >= -halfH && localPoint.y <= halfH {
                guard let name = keystone.name else { return }
                let glyph = name.replacingOccurrences(of: "keystone_", with: "")
                if glyph == "⌫" {
                    adjutant?.dialPadDidRequestErasure()
                } else if glyph == "✓" {
                    adjutant?.dialPadDidConfirmEntry()
                } else {
                    adjutant?.dialPadDidCommitNumeral(glyph)
                }
                return
            }
        }
    }
}
