import UIKit
import SpriteKit

struct ChromaticPalette {
    static let glacialAzure = UIColor(red: 0.31, green: 0.67, blue: 1.0, alpha: 1.0)
    static let seraphicLavender = UIColor(red: 0.63, green: 0.55, blue: 0.82, alpha: 1.0)
    static let effervescentCoral = UIColor(red: 1.0, green: 0.42, blue: 0.42, alpha: 1.0)
    static let luminescentAmber = UIColor(red: 1.0, green: 0.85, blue: 0.24, alpha: 1.0)
    static let verdantMalachite = UIColor(red: 0.42, green: 0.80, blue: 0.47, alpha: 1.0)
    static let obsidianDepth = UIColor(red: 0.18, green: 0.20, blue: 0.21, alpha: 1.0)
    static let alabasterMist = UIColor(white: 1.0, alpha: 0.92)
    static let cinnabarAlert = UIColor(red: 0.93, green: 0.35, blue: 0.14, alpha: 1.0)
    static let celestialTeal = UIColor(red: 0.0, green: 0.82, blue: 0.76, alpha: 1.0)
    static let prismaticViolet = UIColor(red: 0.56, green: 0.27, blue: 0.96, alpha: 1.0)
    static let zephyrMint = UIColor(red: 0.56, green: 0.93, blue: 0.74, alpha: 1.0)
    static let duskRosePetal = UIColor(red: 1.0, green: 0.62, blue: 0.73, alpha: 1.0)

    static func fabricateGradientTexture(magnitude: CGSize,
                                         zenithHue: UIColor,
                                         nadirHue: UIColor) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: magnitude)
        let portrait = renderer.image { ctx in
            let spectrum = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: [zenithHue.cgColor, nadirHue.cgColor] as CFArray,
                                      locations: [0.0, 1.0])!
            ctx.cgContext.drawLinearGradient(spectrum,
                                            start: CGPoint(x: magnitude.width / 2, y: 0),
                                            end: CGPoint(x: magnitude.width / 2, y: magnitude.height),
                                            options: [])
        }
        return SKTexture(image: portrait)
    }

    static func fabricateRadialTexture(magnitude: CGSize,
                                       coreHue: UIColor,
                                       peripheryHue: UIColor) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: magnitude)
        let portrait = renderer.image { ctx in
            let spectrum = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: [coreHue.cgColor, peripheryHue.cgColor] as CFArray,
                                      locations: [0.0, 1.0])!
            let epicenter = CGPoint(x: magnitude.width / 2, y: magnitude.height / 2)
            let radius = max(magnitude.width, magnitude.height) / 2
            ctx.cgContext.drawRadialGradient(spectrum,
                                            startCenter: epicenter, startRadius: 0,
                                            endCenter: epicenter, endRadius: radius,
                                            options: .drawsAfterEndLocation)
        }
        return SKTexture(image: portrait)
    }
}
