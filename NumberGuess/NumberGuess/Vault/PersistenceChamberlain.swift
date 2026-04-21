import Foundation

class PersistenceChamberlain {
    static let warden = PersistenceChamberlain()
    private let repository = UserDefaults.standard

    private enum ArchiveKey: String {
        case coinageBalance   = "ng_coinage_balance"
        case highestEchelon   = "ng_highest_echelon"
        case cascadeStreak    = "ng_cascade_streak"
        case cumulativeMerit  = "ng_cumulative_merit"
        case totalVictories   = "ng_total_victories"
    }

    private init() {
        if repository.object(forKey: ArchiveKey.coinageBalance.rawValue) == nil {
            repository.set(100, forKey: ArchiveKey.coinageBalance.rawValue)
        }
        if repository.object(forKey: ArchiveKey.highestEchelon.rawValue) == nil {
            repository.set(1, forKey: ArchiveKey.highestEchelon.rawValue)
        }
    }

    // MARK: - Coinage

    func retrieveCoinageBalance() -> Int {
        return repository.integer(forKey: ArchiveKey.coinageBalance.rawValue)
    }

    func depositCoinage(_ amount: Int) {
        let current = retrieveCoinageBalance()
        repository.set(current + amount, forKey: ArchiveKey.coinageBalance.rawValue)
    }

    func deductCoinage(_ amount: Int) {
        let current = retrieveCoinageBalance()
        repository.set(max(0, current - amount), forKey: ArchiveKey.coinageBalance.rawValue)
    }

    // MARK: - Echelon Progress

    func retrieveHighestEchelon() -> Int {
        return max(1, repository.integer(forKey: ArchiveKey.highestEchelon.rawValue))
    }

    func advanceEchelon(_ echelon: Int) {
        let current = retrieveHighestEchelon()
        if echelon + 1 > current {
            repository.set(echelon + 1, forKey: ArchiveKey.highestEchelon.rawValue)
        }
    }

    // MARK: - Streak

    func retrieveStreakCount() -> Int {
        return repository.integer(forKey: ArchiveKey.cascadeStreak.rawValue)
    }

    func incrementStreak() {
        let current = retrieveStreakCount()
        repository.set(current + 1, forKey: ArchiveKey.cascadeStreak.rawValue)
    }

    func resetStreak() {
        repository.set(0, forKey: ArchiveKey.cascadeStreak.rawValue)
    }

    // MARK: - Merit

    func retrieveCumulativeMerit() -> Int {
        return repository.integer(forKey: ArchiveKey.cumulativeMerit.rawValue)
    }

    func accrueMerit(_ points: Int) {
        let current = retrieveCumulativeMerit()
        repository.set(current + points, forKey: ArchiveKey.cumulativeMerit.rawValue)
    }

    // MARK: - Victories

    func retrieveTotalVictories() -> Int {
        return repository.integer(forKey: ArchiveKey.totalVictories.rawValue)
    }

    func incrementVictories() {
        let current = retrieveTotalVictories()
        repository.set(current + 1, forKey: ArchiveKey.totalVictories.rawValue)
    }
}
