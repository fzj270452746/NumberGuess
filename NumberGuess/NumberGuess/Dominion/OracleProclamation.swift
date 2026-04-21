import Foundation

enum OracleProclamation {
    case excessiveAscent    // too high
    case deficientDescent   // too low
    case proximateVicinity  // close (diff <= 10)
    case imminentConvergence // very close (diff <= 3)
    case bullseyeTriumph    // correct

    var inscriptionText: String {
        switch self {
        case .excessiveAscent:     return "Too High!"
        case .deficientDescent:    return "Too Low!"
        case .proximateVicinity:   return "Getting Close!"
        case .imminentConvergence: return "Almost There!"
        case .bullseyeTriumph:     return "Correct!"
        }
    }

    var correspondingAsset: String {
        switch self {
        case .excessiveAscent:     return "icon_hint_high"
        case .deficientDescent:    return "icon_hint_low"
        case .proximateVicinity:   return "icon_hint_close"
        case .imminentConvergence: return "icon_hint_veryclose"
        case .bullseyeTriumph:     return "icon_hint_correct"
        }
    }
}

enum VerdictRank: String {
    case sovereign = "S"
    case admirable = "A"
    case baseline  = "B"
    case cursory   = "C"

    var correspondingAsset: String {
        switch self {
        case .sovereign:  return "badge_rank_s"
        case .admirable:  return "badge_rank_a"
        case .baseline:   return "badge_rank_b"
        case .cursory:    return "badge_rank_c"
        }
    }
}
