import SpriteKit

class ChronographBadgeNode: SKNode {
    private let timerIcon: SKSpriteNode
    private let elapsedLabel: SKLabelNode
    private var elapsedSeconds: Int = 0
    private var chronoTimer: Timer?

    override init() {
        timerIcon = SKSpriteNode(imageNamed: "icon_timer")
        timerIcon.size = CGSize(width: 20, height: 20)

        elapsedLabel = SKLabelNode()
        elapsedLabel.fontSize = 15
        elapsedLabel.fontColor = .white
        elapsedLabel.fontName = "AvenirNext-DemiBold"
        elapsedLabel.verticalAlignmentMode = .center
        elapsedLabel.horizontalAlignmentMode = .left
        elapsedLabel.text = "00:00"

        super.init()

        timerIcon.position = CGPoint(x: -30, y: 0)
        elapsedLabel.position = CGPoint(x: -10, y: 0)
        addChild(timerIcon)
        addChild(elapsedLabel)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func commenceChronograph() {
        elapsedSeconds = 0
        chronoTimer?.invalidate()
        chronoTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedSeconds += 1
            let minutes = self.elapsedSeconds / 60
            let seconds = self.elapsedSeconds % 60
            self.elapsedLabel.text = String(format: "%02d:%02d", minutes, seconds)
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
