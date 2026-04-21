import Foundation

class CascadeStreakLedger {
    static let sentinel = CascadeStreakLedger()
    private let vaultKeeper = PersistenceChamberlain.warden

    private init() {}

    var consecutiveTriumphs: Int {
        return vaultKeeper.retrieveStreakCount()
    }

    var currentMultiplier: Double {
        let streak = consecutiveTriumphs
        if streak >= 10 { return 3.0 }
        if streak >= 5  { return 2.0 }
        if streak >= 3  { return 1.5 }
        return 1.0
    }

    var multiplierLabel: String {
        let m = currentMultiplier
        if m >= 2.0 { return "x\(Int(m))" }
        if m > 1.0  { return "x1.5" }
        return ""
    }

    func registerTriumph() {
        vaultKeeper.incrementStreak()
    }

    func registerFiasco() {
        vaultKeeper.resetStreak()
    }
}
