import SpriteKit

final class RealmTransitionArbiter {
    static let sovereign = RealmTransitionArbiter()
    private init() {}

    weak var celestialView: SKView?

    func translocateToScene(_ destination: SKScene,
                            metamorphosis: SKTransition? = nil) {
        guard let portal = celestialView else { return }
        destination.scaleMode = .aspectFill
        if let morph = metamorphosis {
            portal.presentScene(destination, transition: morph)
        } else {
            let defaultMorph = SKTransition.fade(withDuration: 0.5)
            portal.presentScene(destination, transition: defaultMorph)
        }
    }

    func translocateToLobby() {
        let anteroom = LobbyAnteroomScene(size: ProportionCanon.sceneDimensions)
        let morph = SKTransition.moveIn(with: .left, duration: 0.4)
        translocateToScene(anteroom, metamorphosis: morph)
    }

    func translocateToArena(echelon: Int) {
        let arena = EnigmaArenaScene(size: ProportionCanon.sceneDimensions)
        arena.currentEchelon = echelon
        let morph = SKTransition.push(with: .left, duration: 0.4)
        translocateToScene(arena, metamorphosis: morph)
    }

    func translocateToTriumph(echelon: Int,
                               meritTally: Int,
                               coinsEarned: Int,
                               verdictRank: VerdictRank,
                               attemptsExpended: Int,
                               maxAttempts: Int) {
        let epilogue = TriumphEpilogueScene(size: ProportionCanon.sceneDimensions)
        epilogue.concludedEchelon = echelon
        epilogue.accruedMerit = meritTally
        epilogue.dispensedCoinage = coinsEarned
        epilogue.bestowedRank = verdictRank
        epilogue.attemptsExpended = attemptsExpended
        epilogue.maxAttempts = maxAttempts
        let morph = SKTransition.doorway(withDuration: 0.6)
        translocateToScene(epilogue, metamorphosis: morph)
    }

    func translocateToFiasco(echelon: Int, clandestineAnswer: Int) {
        let revelation = FiascoRevelationScene(size: ProportionCanon.sceneDimensions)
        revelation.concludedEchelon = echelon
        revelation.clandestineAnswer = clandestineAnswer
        let morph = SKTransition.fade(withDuration: 0.5)
        translocateToScene(revelation, metamorphosis: morph)
    }
}
