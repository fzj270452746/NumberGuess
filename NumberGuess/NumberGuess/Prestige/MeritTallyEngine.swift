import Foundation

struct MeritTallyEngine {
    static func synthesizeTally(attemptsExpended: Int,
                                 maxAttempts: Int,
                                 catalystsUsed: Int,
                                 echelon: Int) -> (points: Int, rank: VerdictRank, coins: Int) {
        let rank = VerdictAdjudicator.pronounceVerdict(
            attemptsExpended: attemptsExpended,
            maxAttempts: maxAttempts,
            catalystsUsed: catalystsUsed
        )
        let points = VerdictAdjudicator.computeMeritPoints(
            attemptsExpended: attemptsExpended,
            maxAttempts: maxAttempts,
            catalystsUsed: catalystsUsed,
            echelon: echelon
        )
        let streakMultiplier = CascadeStreakLedger.sentinel.currentMultiplier
        let coins = VerdictAdjudicator.computeCoinageReward(
            echelon: echelon,
            verdictRank: rank,
            streakMultiplier: streakMultiplier
        )
        return (points, rank, coins)
    }
}
