import SwiftUI

struct ConfettiParticle {

    // MARK: -
    // MARK: - Public variables

    let x: Float
    let initialY: Float
    let size: Float
    let color: Color
    let speed: Float
    let rotationSpeed: Float
    let wobbleAmplitude: Float
    let wobbleFrequency: Float
    let isCircle: Bool

    static let confettiColors: [Color] = [
        Color(hex: 0xFFDD_600B),
        Color(hex: 0xFFFF_D700),
        Color(hex: 0xFFE5_3935),
        Color(hex: 0xFF4C_AF50),
        Color(hex: 0xFF21_96F3),
        Color(hex: 0xFFFF_9800),
        Color(hex: 0xFFE9_1E63),
    ]

    // MARK: -
    // MARK: - Initializer

    init(
        x: Float = Float.random(in: 0...1),
        initialY: Float = Float.random(in: 0...1) * -0.3 - 0.05,
        size: Float = Float.random(in: 0...1) * 4 + 4,
        color: Color = ConfettiParticle.confettiColors.randomElement()!,
        speed: Float = Float.random(in: 0...1) * 1 + 0.5,
        rotationSpeed: Float = Float.random(in: 0...1) * 6 - 3,
        wobbleAmplitude: Float = Float.random(in: 0...1) * 30 + 10,
        wobbleFrequency: Float = Float.random(in: 0...1) * 0.04 + 0.02,
        isCircle: Bool = Bool.random()
    ) {
        self.x = x
        self.initialY = initialY
        self.size = size
        self.color = color
        self.speed = speed
        self.rotationSpeed = rotationSpeed
        self.wobbleAmplitude = wobbleAmplitude
        self.wobbleFrequency = wobbleFrequency
        self.isCircle = isCircle
    }

}

// MARK: -
// MARK: - Color hex init helper

extension Color {
    fileprivate init(hex: UInt32) {
        let a = Double((hex >> 24) & 0xFF) / 255
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}
