import Foundation

enum CatalystArtifact: String, CaseIterable {
    case spectrumScan    = "scan"
    case parityDivination = "oddeven"
    case supremeRevelation = "superhint"

    var denominationLabel: String {
        switch self {
        case .spectrumScan:       return "Range Scan"
        case .parityDivination:   return "Odd/Even"
        case .supremeRevelation:  return "Super Hint"
        }
    }

    var expenditureCost: Int {
        switch self {
        case .spectrumScan:       return 50
        case .parityDivination:   return 50
        case .supremeRevelation:  return 200
        }
    }

    var correspondingAsset: String {
        switch self {
        case .spectrumScan:       return "icon_item_scan"
        case .parityDivination:   return "icon_item_oddeven"
        case .supremeRevelation:  return "icon_item_superhint"
        }
    }

    var synopsisText: String {
        switch self {
        case .spectrumScan:       return "Narrow the range by ~50%"
        case .parityDivination:   return "Reveal if target is odd or even"
        case .supremeRevelation:  return "Reveal a tight range around the target"
        }
    }
}
