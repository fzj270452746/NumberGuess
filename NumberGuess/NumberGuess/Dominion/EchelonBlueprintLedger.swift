import Foundation

struct EchelonBlueprint {
    let echelonIndex: Int
    let numericalFloor: Int
    let numericalCeiling: Int
    let permittedAttempts: Int
}

struct EchelonBlueprintLedger {
    static func retrieveBlueprint(forEchelon echelon: Int) -> EchelonBlueprint {
        let ceiling: Int
        let attempts: Int

        switch echelon {
        case 1:
            ceiling = 10; attempts = 5
        case 2:
            ceiling = 20; attempts = 6
        case 3:
            ceiling = 50; attempts = 7
        case 4:
            ceiling = 100; attempts = 8
        case 5...9:
            ceiling = 100 + (echelon - 4) * 50; attempts = 8 + (echelon - 4)
        case 10...29:
            ceiling = 500 + (echelon - 10) * 25; attempts = 10 + (echelon - 10) / 4
        case 30...49:
            ceiling = 1000 + (echelon - 30) * 200; attempts = 15 + (echelon - 30) / 4
        case 50...99:
            ceiling = 5000 + (echelon - 50) * 100; attempts = 20 + (echelon - 50) / 5
        default:
            ceiling = 10000 + (echelon - 100) * 200; attempts = 50 + (echelon - 100) / 10
        }

        return EchelonBlueprint(echelonIndex: echelon,
                                numericalFloor: 1,
                                numericalCeiling: ceiling,
                                permittedAttempts: attempts)
    }
}
