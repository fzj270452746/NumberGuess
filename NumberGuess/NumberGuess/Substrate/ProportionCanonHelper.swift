import UIKit

struct ProportionCanon {
    static let referenceWidth: CGFloat = 375.0
    static let referenceHeight: CGFloat = 667.0

    static var canvasExtent: CGSize {
        return UIScreen.main.bounds.size
    }

    static func calibratedSpan(_ points: CGFloat) -> CGFloat {
        return points * (canvasExtent.width / referenceWidth)
    }

    static func calibratedAltitude(_ points: CGFloat) -> CGFloat {
        return points * (canvasExtent.height / referenceHeight)
    }

    static func calibratedFont(_ baseSize: CGFloat) -> CGFloat {
        let ratio = min(canvasExtent.width / referenceWidth, canvasExtent.height / referenceHeight)
        return round(baseSize * ratio)
    }

    static var sceneDimensions: CGSize {
        return CGSize(width: referenceWidth, height: referenceHeight)
    }
}
