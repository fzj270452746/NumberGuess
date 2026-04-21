import Foundation

struct VerdictAdjudicator {
    static func pronounceVerdict(attemptsExpended: Int,
                                  maxAttempts: Int,
                                  catalystsUsed: Int) -> VerdictRank {
        let efficiency = Double(attemptsExpended) / Double(maxAttempts)
        let catalystPenalty = Double(catalystsUsed) * 0.1

        let compositeScore = efficiency + catalystPenalty

        if compositeScore <= 0.3 {
            return .sovereign
        } else if compositeScore <= 0.5 {
            return .admirable
        } else if compositeScore <= 0.75 {
            return .baseline
        } else {
            return .cursory
        }
    }

    static func computeCoinageReward(echelon: Int,
                                      verdictRank: VerdictRank,
                                      streakMultiplier: Double) -> Int {
        let baseReward: Int
        switch verdictRank {
        case .sovereign:  baseReward = 100
        case .admirable:  baseReward = 70
        case .baseline:   baseReward = 40
        case .cursory:    baseReward = 20
        }

        let echelonBonus = echelon * 5
        let rawTotal = Double(baseReward + echelonBonus) * streakMultiplier
        return Int(rawTotal)
    }

    static func computeMeritPoints(attemptsExpended: Int,
                                    maxAttempts: Int,
                                    catalystsUsed: Int,
                                    echelon: Int) -> Int {
        let attemptBonus = max(0, (maxAttempts - attemptsExpended) * 15)
        let catalystPenalty = catalystsUsed * 10
        let echelonBonus = echelon * 10
        return max(10, attemptBonus - catalystPenalty + echelonBonus)
    }
}
