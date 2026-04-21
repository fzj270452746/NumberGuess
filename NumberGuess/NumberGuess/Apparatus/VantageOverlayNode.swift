import SpriteKit

class VantageOverlayNode: SKNode {
    private let coinageLabel: SKLabelNode
    private let echelonLabel: SKLabelNode
    private let streakLabel: SKLabelNode
    private let timerLabel: SKLabelNode
    private let coinageIcon: SKSpriteNode
    private let echelonIcon: SKSpriteNode
    private let comboIcon: SKSpriteNode
    private let timerIcon: SKSpriteNode
    private let backdropPlinth: SKShapeNode

    private var elapsedSeconds: Int = 0
    private var chronoTimer: Timer?

    init(canvasWidth: CGFloat) {
        let usableWidth = canvasWidth * 0.78
        let plinthHeight: CGFloat = 40
        backdropPlinth = SKShapeNode(rectOf: CGSize(width: usableWidth, height: plinthHeight), cornerRadius: 12)
        backdropPlinth.fillColor = UIColor.black.withAlphaComponent(0.25)
        backdropPlinth.strokeColor = UIColor.white.withAlphaComponent(0.15)
        backdropPlinth.lineWidth = 1

        let iconDim: CGFloat = 18
        let labelFont: CGFloat = 12

        coinageIcon = SKSpriteNode(imageNamed: "icon_coin")
        coinageIcon.size = CGSize(width: iconDim, height: iconDim)

        coinageLabel = SKLabelNode()
        coinageLabel.fontSize = labelFont
        coinageLabel.fontColor = ChromaticPalette.luminescentAmber
        coinageLabel.fontName = "AvenirNext-Bold"
        coinageLabel.verticalAlignmentMode = .center
        coinageLabel.horizontalAlignmentMode = .left

        echelonIcon = SKSpriteNode(imageNamed: "icon_level")
        echelonIcon.size = CGSize(width: iconDim, height: iconDim)

        echelonLabel = SKLabelNode()
        echelonLabel.fontSize = labelFont
        echelonLabel.fontColor = .white
        echelonLabel.fontName = "AvenirNext-Bold"
        echelonLabel.verticalAlignmentMode = .center
        echelonLabel.horizontalAlignmentMode = .left

        comboIcon = SKSpriteNode(imageNamed: "icon_combo")
        comboIcon.size = CGSize(width: iconDim, height: iconDim)

        streakLabel = SKLabelNode()
        streakLabel.fontSize = labelFont
        streakLabel.fontColor = ChromaticPalette.effervescentCoral
        streakLabel.fontName = "AvenirNext-Bold"
        streakLabel.verticalAlignmentMode = .center
        streakLabel.horizontalAlignmentMode = .left

        timerIcon = SKSpriteNode(imageNamed: "icon_timer")
        timerIcon.size = CGSize(width: iconDim, height: iconDim)

        timerLabel = SKLabelNode()
        timerLabel.fontSize = labelFont
        timerLabel.fontColor = .white
        timerLabel.fontName = "AvenirNext-DemiBold"
        timerLabel.verticalAlignmentMode = .center
        timerLabel.horizontalAlignmentMode = .left
        timerLabel.text = "00:00"

        super.init()

        addChild(backdropPlinth)

        let segmentWidth = usableWidth / 4
        let startX = -usableWidth / 2

        coinageIcon.position = CGPoint(x: startX + 8, y: 0)
        coinageLabel.position = CGPoint(x: startX + 8 + iconDim + 3, y: 0)
        addChild(coinageIcon)
        addChild(coinageLabel)

        echelonIcon.position = CGPoint(x: startX + segmentWidth + 8, y: 0)
        echelonLabel.position = CGPoint(x: startX + segmentWidth + 8 + iconDim + 3, y: 0)
        addChild(echelonIcon)
        addChild(echelonLabel)

        comboIcon.position = CGPoint(x: startX + segmentWidth * 2 + 8, y: 0)
        streakLabel.position = CGPoint(x: startX + segmentWidth * 2 + 8 + iconDim + 3, y: 0)
        addChild(comboIcon)
        addChild(streakLabel)

        timerIcon.position = CGPoint(x: startX + segmentWidth * 3 + 8, y: 0)
        timerLabel.position = CGPoint(x: startX + segmentWidth * 3 + 8 + iconDim + 3, y: 0)
        addChild(timerIcon)
        addChild(timerLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func refreshVantageData(coinage: Int, echelon: Int, streak: Int) {
        coinageLabel.text = "\(coinage)"
        echelonLabel.text = "Lv.\(echelon)"
        streakLabel.text = streak > 0 ? "\(streak)🔥" : "0"
    }

    // MARK: - Integrated Chronograph

    func commenceChronograph() {
        elapsedSeconds = 0
        chronoTimer?.invalidate()
        chronoTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedSeconds += 1
            let minutes = self.elapsedSeconds / 60
            let seconds = self.elapsedSeconds % 60
            self.timerLabel.text = String(format: "%02d:%02d", minutes, seconds)
        }
    }

    func ceaseChronograph() {
        chronoTimer?.invalidate()
        chronoTimer = nil
    }

    func retrieveElapsedSeconds() -> Int {
        return elapsedSeconds
    }

    deinit {
        chronoTimer?.invalidate()
    }
}
