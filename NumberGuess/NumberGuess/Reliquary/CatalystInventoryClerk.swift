import Foundation

class CatalystInventoryClerk {
    private let vaultKeeper = PersistenceChamberlain.warden

    func canAffordArtifact(_ artifact: CatalystArtifact) -> Bool {
        return vaultKeeper.retrieveCoinageBalance() >= artifact.expenditureCost
    }

    func procureArtifact(_ artifact: CatalystArtifact, engine: ArcanaForgeEngine) -> CatalystOutcome? {
        guard canAffordArtifact(artifact) else { return nil }
        vaultKeeper.deductCoinage(artifact.expenditureCost)

        switch artifact {
        case .spectrumScan:
            if let bounds = engine.deployScanCatalyst() {
                return .rangeNarrowed(lower: bounds.newLower, upper: bounds.newUpper)
            }
        case .parityDivination:
            if let parity = engine.deployParityCatalyst() {
                return .parityRevealed(parity)
            }
        case .supremeRevelation:
            if let hint = engine.deploySuperCatalyst() {
                return .superHintRevealed(lower: hint.hintLower, upper: hint.hintUpper)
            }
        }
        return nil
    }
}

enum CatalystOutcome {
    case rangeNarrowed(lower: Int, upper: Int)
    case parityRevealed(String)
    case superHintRevealed(lower: Int, upper: Int)

    var displayInscription: String {
        switch self {
        case .rangeNarrowed(let lo, let hi):
            return "Range narrowed to \(lo) ~ \(hi)"
        case .parityRevealed(let parity):
            return "The target is \(parity)!"
        case .superHintRevealed(let lo, let hi):
            return "Target is between \(lo) ~ \(hi)"
        }
    }
}
