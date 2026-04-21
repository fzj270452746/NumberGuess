import Foundation

class ArcanaForgeEngine {
    private(set) var clandestineNumeral: Int = 0
    private(set) var currentBlueprint: EchelonBlueprint
    private(set) var expendedAttempts: Int = 0
    private(set) var catalystsDeployed: Int = 0
    private(set) var activeLowerBound: Int = 1
    private(set) var activeUpperBound: Int = 100
    private(set) var parityRevealed: Bool = false
    private(set) var isSessionConcluded: Bool = false
    private(set) var isVictorious: Bool = false

    var remainingAttempts: Int {
        return currentBlueprint.permittedAttempts - expendedAttempts
    }

    init(echelon: Int) {
        self.currentBlueprint = EchelonBlueprintLedger.retrieveBlueprint(forEchelon: echelon)
        self.activeLowerBound = currentBlueprint.numericalFloor
        self.activeUpperBound = currentBlueprint.numericalCeiling
        self.clandestineNumeral = Int.random(in: activeLowerBound...activeUpperBound)
    }

    func adjudicateConjecture(_ hypothesis: Int) -> OracleProclamation {
        guard !isSessionConcluded else { return .bullseyeTriumph }
        expendedAttempts += 1

        if hypothesis == clandestineNumeral {
            isSessionConcluded = true
            isVictorious = true
            return .bullseyeTriumph
        }

        if remainingAttempts <= 0 {
            isSessionConcluded = true
            isVictorious = false
        }

        let divergence = abs(hypothesis - clandestineNumeral)

        if divergence <= 3 {
            return .imminentConvergence
        } else if divergence <= 10 {
            return .proximateVicinity
        } else if hypothesis > clandestineNumeral {
            if hypothesis < activeUpperBound { activeUpperBound = hypothesis }
            return .excessiveAscent
        } else {
            if hypothesis > activeLowerBound { activeLowerBound = hypothesis }
            return .deficientDescent
        }
    }

    // MARK: - Catalyst (Item) Effects

    func deployScanCatalyst() -> (newLower: Int, newUpper: Int)? {
        guard !isSessionConcluded else { return nil }
        catalystsDeployed += 1
        let span = activeUpperBound - activeLowerBound
        let reduction = span / 4

        if clandestineNumeral - reduction >= activeLowerBound {
            activeLowerBound = max(activeLowerBound, clandestineNumeral - reduction - Int.random(in: 0...max(1, reduction/2)))
        }
        if clandestineNumeral + reduction <= activeUpperBound {
            activeUpperBound = min(activeUpperBound, clandestineNumeral + reduction + Int.random(in: 0...max(1, reduction/2)))
        }

        if activeLowerBound > clandestineNumeral { activeLowerBound = clandestineNumeral }
        if activeUpperBound < clandestineNumeral { activeUpperBound = clandestineNumeral }

        return (activeLowerBound, activeUpperBound)
    }

    func deployParityCatalyst() -> String? {
        guard !isSessionConcluded, !parityRevealed else { return nil }
        catalystsDeployed += 1
        parityRevealed = true
        return clandestineNumeral % 2 == 0 ? "Even" : "Odd"
    }

    func deploySuperCatalyst() -> (hintLower: Int, hintUpper: Int)? {
        guard !isSessionConcluded else { return nil }
        catalystsDeployed += 1
        let span = activeUpperBound - activeLowerBound
        let hintRadius = max(1, span / 20)
        let lo = max(activeLowerBound, clandestineNumeral - hintRadius)
        let hi = min(activeUpperBound, clandestineNumeral + hintRadius)
        return (lo, hi)
    }
}
