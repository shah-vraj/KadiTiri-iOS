import Foundation

struct PoopParticle {
    let x: Float
    let initialY: Float
    let size: Float
    let speed: Float
    let rotationAngle: Float

    // MARK: -
    // MARK: - Initializer

    init(
        x: Float = Float.random(in: 0...1),
        initialY: Float = Float.random(in: 0...1) * -0.4 - 0.05,
        size: Float = Float.random(in: 0...1) * 12 + 20,
        speed: Float = Float.random(in: 0...1) * 0.6 + 0.6,
        rotationAngle: Float = Float.random(in: 0...1) * 30 - 15
    ) {
        self.x = x
        self.initialY = initialY
        self.size = size
        self.speed = speed
        self.rotationAngle = rotationAngle
    }
}
