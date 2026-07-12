import SwiftUI

struct PetalData {
    let startX: CGFloat
    let startY: CGFloat
    let targetX: CGFloat
    let targetY: CGFloat
    let startRotation: CGFloat
    let targetRotation: CGFloat
    let length: CGFloat
    let width: CGFloat
    let baseColor: Color
    let tipColor: Color
    let spiralTurns: CGFloat
}

struct BackgroundParticle {
    let xOffset: CGFloat
    let yOffset: CGFloat
    let speed: CGFloat
    let radius: CGFloat
    let alphaFactor: CGFloat
    let color: Color
    let driftAmplitude: CGFloat
}

struct TouchSparkle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    let vx: CGFloat
    let vy: CGFloat
    let color: Color
    let size: CGFloat
    let maxLife: CGFloat
    var currentLife: CGFloat
}

func generatePetals(screenWidth: CGFloat, screenHeight: CGFloat) -> [PetalData] {
    var petals: [PetalData] = []
    var rng = SeededRandom(seed: 42)

    // 1. CORE (INNERMOST): 6 leaves
    let innerCount = 6
    for i in 0..<innerCount {
        let angle = CGFloat(i) * (2 * .pi / CGFloat(innerCount)) + (rng.nextFloat() * 0.15 - 0.075)
        let radiusDp = rng.nextFloat() * 4 + 6
        let radius = radiusDp * 1.0 // approximate dp-to-pt

        let targetX = cos(angle) * radius
        let targetY = sin(angle) * radius

        let lengthDp = rng.nextFloat() * 6 + 36
        let widthDp = lengthDp * (0.5 + rng.nextFloat() * 0.08)

        let targetRotation = angle * 180 / .pi + 90 + (rng.nextFloat() * 20 - 10)
        let baseColor = Color(red: 0.059, green: 0.243, blue: 0.145)  // #0F3E25
        let tipColor = Color(red: 0.137, green: 0.365, blue: 0.239)   // #235D3D

        let startAngle = angle + (rng.nextFloat() * 1.5 + 1.0) * (rng.nextBool() ? 1 : -1)
        let startRadius = max(screenWidth, screenHeight) * (1.1 + rng.nextFloat() * 0.3)
        let startX = cos(startAngle) * startRadius
        let startY = sin(startAngle) * startRadius

        petals.append(PetalData(
            startX: startX, startY: startY,
            targetX: targetX, targetY: targetY,
            startRotation: rng.nextFloat() * 720 - 360,
            targetRotation: targetRotation,
            length: lengthDp * 1.0, width: widthDp * 1.0,
            baseColor: baseColor, tipColor: tipColor,
            spiralTurns: (rng.nextFloat() * 1.2 + 1.2) * (rng.nextBool() ? 1 : -1)
        ))
    }

    // 2. MIDDLE LAYER: 8 leaves
    let middleCount = 8
    for i in 0..<middleCount {
        let angle = CGFloat(i) * (2 * .pi / CGFloat(middleCount)) + (rng.nextFloat() * 0.2 - 0.1) + (.pi / CGFloat(middleCount))
        let radiusDp = rng.nextFloat() * 6 + 16
        let radius = radiusDp * 1.0

        let targetX = cos(angle) * radius
        let targetY = sin(angle) * radius

        let lengthDp = rng.nextFloat() * 8 + 50
        let widthDp = lengthDp * (0.52 + rng.nextFloat() * 0.08)

        let targetRotation = angle * 180 / .pi + 90 + (rng.nextFloat() * 30 - 15)
        let baseColor = Color(red: 0.114, green: 0.435, blue: 0.259)  // #1D6F42
        let tipColor = Color(red: 0.220, green: 0.557, blue: 0.235)   // #388E3C

        let startAngle = angle + (rng.nextFloat() * 1.5 + 1.0) * (rng.nextBool() ? 1 : -1)
        let startRadius = max(screenWidth, screenHeight) * (1.1 + rng.nextFloat() * 0.3)
        let startX = cos(startAngle) * startRadius
        let startY = sin(startAngle) * startRadius

        petals.append(PetalData(
            startX: startX, startY: startY,
            targetX: targetX, targetY: targetY,
            startRotation: rng.nextFloat() * 720 - 360,
            targetRotation: targetRotation,
            length: lengthDp * 1.0, width: widthDp * 1.0,
            baseColor: baseColor, tipColor: tipColor,
            spiralTurns: (rng.nextFloat() * 1.2 + 1.2) * (rng.nextBool() ? 1 : -1)
        ))
    }

    // 3. OUTER LAYER: 10 leaves
    let outerCount = 10
    for i in 0..<outerCount {
        let angle = CGFloat(i) * (2 * .pi / CGFloat(outerCount)) + (rng.nextFloat() * 0.25 - 0.125)
        let radiusDp = rng.nextFloat() * 10 + 32
        let radius = radiusDp * 1.0

        let targetX = cos(angle) * radius
        let targetY = sin(angle) * radius

        let lengthDp = rng.nextFloat() * 10 + 64
        let widthDp = lengthDp * (0.55 + rng.nextFloat() * 0.06)

        let targetRotation = angle * 180 / .pi + 90 + (rng.nextFloat() * 40 - 20)
        let baseColor = Color(red: 0.180, green: 0.490, blue: 0.196)  // #2E7D32
        let tipColor = Color(red: 0.506, green: 0.780, blue: 0.518)   // #81C784

        let startAngle = angle + (rng.nextFloat() * 1.5 + 1.0) * (rng.nextBool() ? 1 : -1)
        let startRadius = max(screenWidth, screenHeight) * (1.1 + rng.nextFloat() * 0.3)
        let startX = cos(startAngle) * startRadius
        let startY = sin(startAngle) * startRadius

        petals.append(PetalData(
            startX: startX, startY: startY,
            targetX: targetX, targetY: targetY,
            startRotation: rng.nextFloat() * 720 - 360,
            targetRotation: targetRotation,
            length: lengthDp * 1.0, width: widthDp * 1.0,
            baseColor: baseColor, tipColor: tipColor,
            spiralTurns: (rng.nextFloat() * 1.2 + 1.2) * (rng.nextBool() ? 1 : -1)
        ))
    }

    // 4. ACCENT GOLDEN LEAVES: 4 leaves
    let whiteCount = 4
    for i in 0..<whiteCount {
        let angle = CGFloat(i) * (2 * .pi / CGFloat(whiteCount)) + (rng.nextFloat() * 0.3 - 0.15) + 0.5
        let radiusDp = rng.nextFloat() * 12 + 24
        let radius = radiusDp * 1.0

        let targetX = cos(angle) * radius
        let targetY = sin(angle) * radius

        let lengthDp = rng.nextFloat() * 8 + 52
        let widthDp = lengthDp * 0.52

        let targetRotation = angle * 180 / .pi + 90 + (rng.nextFloat() * 30 - 15)
        let baseColor = Color(red: 0.773, green: 0.608, blue: 0.153)  // #C59B27
        let tipColor = Color(red: 1.0, green: 0.843, blue: 0.0)       // #FFD700

        let startAngle = angle + (rng.nextFloat() * 1.5 + 1.0) * (rng.nextBool() ? 1 : -1)
        let startRadius = max(screenWidth, screenHeight) * (1.1 + rng.nextFloat() * 0.3)
        let startX = cos(startAngle) * startRadius
        let startY = sin(startAngle) * startRadius

        petals.append(PetalData(
            startX: startX, startY: startY,
            targetX: targetX, targetY: targetY,
            startRotation: rng.nextFloat() * 720 - 360,
            targetRotation: targetRotation,
            length: lengthDp * 1.0, width: widthDp * 1.0,
            baseColor: baseColor, tipColor: tipColor,
            spiralTurns: (rng.nextFloat() * 1.2 + 1.2) * (rng.nextBool() ? 1 : -1)
        ))
    }

    return petals
}

func generateParticles() -> [BackgroundParticle] {
    var rng = SeededRandom(seed: 123)
    return (0..<32).map { _ in
        let isBokeh = rng.nextFloat() < 0.35
        let color: Color
        if isBokeh {
            color = rng.nextBool()
                ? Color(red: 0.565, green: 0.878, blue: 0.753, opacity: 0.667)  // #AA90E0C0
                : Color(red: 0.506, green: 0.780, blue: 0.518, opacity: 0.667)  // #AA81C784
        } else {
            color = rng.nextBool()
                ? Color(red: 1.0, green: 0.843, blue: 0.0)                       // #FFFFD700
                : Color(red: 0.894, green: 0.773, blue: 0.459)                  // #FFE4C575
        }
        return BackgroundParticle(
            xOffset: CGFloat(rng.nextFloat()),
            yOffset: CGFloat(rng.nextFloat()),
            speed: CGFloat(rng.nextFloat() * 0.12 + 0.04),
            radius: CGFloat(isBokeh ? (rng.nextFloat() * 18 + 10) : (rng.nextFloat() * 4 + 2.5)),
            alphaFactor: CGFloat(isBokeh ? 0.18 : 0.65),
            color: color,
            driftAmplitude: CGFloat(rng.nextFloat() * 30 + 8)
        )
    }
}

// Simple seeded random generator for deterministic layouts
struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed
    }

    mutating func nextFloat() -> CGFloat {
        state = state &* 6364136223846793005 &+ 1
        let floatVal = CGFloat(state & 0xFFFFFFFF) / CGFloat(0xFFFFFFFF)
        return floatVal
    }

    mutating func nextBool() -> Bool {
        return nextFloat() < 0.5
    }
}
