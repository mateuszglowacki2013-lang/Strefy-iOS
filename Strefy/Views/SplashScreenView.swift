import SwiftUI

struct SplashScreenView: View {
    let onSplashComplete: () -> Void

    @State private var startAnimation = false
    @State private var showWelcome = false
    @State private var showStrefy = false
    @State private var backgroundTime: CGFloat = 0
    @State private var touchSparkles: [TouchSparkle] = []
    @State private var timer: Timer?

    let petals: [PetalData]
    let particles: [BackgroundParticle]

    init(onSplashComplete: @escaping () -> Void) {
        self.onSplashComplete = onSplashComplete
        let screenSize = UIScreen.main.bounds.size
        self.petals = generatePetals(screenWidth: screenSize.width, screenHeight: screenSize.height)
        self.particles = generateParticles()
    }

    // Animation progress (0 to 1) over 4 seconds
    private var progress: CGFloat {
        startAnimation ? 1.0 : 0.0
    }

    // Breathing animation
    @State private var breatheScale: CGFloat = 0.98

    // Central pulse
    @State private var centralPulseScale: CGFloat = 0.9
    @State private var centralPulseAlpha: CGFloat = 0.25

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let center = CGPoint(x: size.width / 2, y: size.height / 2)

            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.024, green: 0.094, blue: 0.067),   // #061811
                        Color(red: 0.078, green: 0.231, blue: 0.165)    // #143B2A
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // Canvas for all drawing
                Canvas { context, _ in
                    drawParticles(context: context, size: size)
                    drawAura(context: context, center: center)
                    drawPetals(context: context, center: center)
                    drawSparkles(context: context)
                }

                // Welcome text
                if showWelcome {
                    Text("Welcome")
                        .font(.system(size: 54, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 0.7)).combined(with: .move(edge: .top)),
                            removal: .opacity
                        ))
                }

                // STREFY text at bottom
                if showStrefy {
                    VStack {
                        Spacer()
                        Text("S T R E F Y")
                            .font(.system(size: 24, weight: .bold, design: .serif))
                            .foregroundColor(Color(red: 0.690, green: 0.063, blue: 0.275)) // #B01046
                            .kerning(6)
                            .padding(.bottom, 64)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .bottom)),
                                removal: .opacity
                            ))
                    }
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        spawnSparkles(at: value.location)
                    }
            )
        }
        .onAppear {
            startSplashSequence()
            startBackgroundAnimation()
        }
        .onDisappear {
            cleanup()
        }
    }

    // MARK: - Drawing Functions

    private func drawParticles(context: GraphicsContext, size: CGSize) {
        guard startAnimation else { return }
        for p in particles {
            let totalDriftY = size.height * p.speed * (backgroundTime / 12)
            var currentY = size.height * p.yOffset - totalDriftY
            while currentY < 0 { currentY += size.height }
            while currentY > size.height { currentY -= size.height }

            let sway = sin(backgroundTime * 0.5 + p.yOffset * 8) * p.driftAmplitude
            var currentX = size.width * p.xOffset + sway
            if currentX < 0 { currentX += size.width }
            if currentX > size.width { currentX -= size.width }

            let rect = CGRect(
                x: currentX - p.radius,
                y: currentY - p.radius,
                width: p.radius * 2,
                height: p.radius * 2
            )

            context.fill(
                Path(ellipseIn: rect),
                with: .color(p.color.opacity(p.alphaFactor * progress))
            )
        }
    }

    private func drawAura(context: GraphicsContext, center: CGPoint) {
        guard startAnimation else { return }
        let auraRadius: CGFloat = 160 * centralPulseScale * progress
        guard auraRadius > 0 else { return }

        let auraRect = CGRect(
            x: center.x - auraRadius,
            y: center.y - auraRadius,
            width: auraRadius * 2,
            height: auraRadius * 2
        )

        let gradient = Gradient(colors: [
            Color(red: 0.506, green: 0.780, blue: 0.518, opacity: 0.4),
            Color(red: 0.506, green: 0.780, blue: 0.518, opacity: 0)
        ])

        context.fill(
            Path(ellipseIn: auraRect),
            with: .radialGradient(
                gradient,
                center: center,
                startRadius: 0,
                endRadius: auraRadius
            )
        )
    }

    private func drawPetals(context: GraphicsContext, center: CGPoint) {
        guard startAnimation else { return }
        let finalBreatheScale = 1.0 + (breatheScale - 1.0) * progress

        for petal in petals {
            let startAngle = atan2(petal.startY, petal.startX)
            let targetAngle = atan2(petal.targetY, petal.targetX)
            let totalSweepAngle = (targetAngle - startAngle) + (petal.spiralTurns * 2 * .pi)
            let currentAngle = startAngle + totalSweepAngle * progress

            let startRadius = sqrt(petal.startX * petal.startX + petal.startY * petal.startY)
            let targetRadius = sqrt(petal.targetX * petal.targetX + petal.targetY * petal.targetY) * finalBreatheScale
            let currentRadius = startRadius + (targetRadius - startRadius) * progress

            let currentX = center.x + cos(currentAngle) * currentRadius
            let currentY = center.y + sin(currentAngle) * currentRadius
            let currentRotation = petal.startRotation + (petal.targetRotation - petal.startRotation) * progress

            let l = petal.length * finalBreatheScale
            let w = petal.width * finalBreatheScale

            // Create leaf path
            var leafPath = Path()
            leafPath.move(to: CGPoint(x: -l / 2, y: 0))
            leafPath.addCurve(
                to: CGPoint(x: l / 2, y: 0),
                control1: CGPoint(x: -l / 4, y: -w / 1.8),
                control2: CGPoint(x: l / 4, y: -w / 2.2)
            )
            leafPath.addCurve(
                to: CGPoint(x: -l / 2, y: 0),
                control1: CGPoint(x: l / 4, y: w / 2.2),
                control2: CGPoint(x: -l / 4, y: w / 1.8)
            )

            // Apply transforms
            var transform = CGAffineTransform.identity
                .translatedBy(x: currentX, y: currentY)
                .rotated(by: currentRotation * .pi / 180)

            let transformedPath = leafPath.applying(transform)

            // Drop shadow
            let shadowTransform = transform.translatedBy(x: 8, y: 8)
            let shadowPath = leafPath.applying(shadowTransform)
            context.fill(shadowPath, with: .color(Color.black.opacity(0.12)))

            // Gradient shading along leaf's longitudinal axis
            let gradientStart = CGPoint(x: currentX, y: currentY).applying(
                CGAffineTransform(translationX: 0, y: 0)
                    .rotated(by: currentRotation * .pi / 180)
                    .translatedBy(x: -l / 2, y: 0)
            )
            let gradientEnd = CGPoint(x: currentX, y: currentY).applying(
                CGAffineTransform(translationX: 0, y: 0)
                    .rotated(by: currentRotation * .pi / 180)
                    .translatedBy(x: l / 2, y: 0)
            )

            let leafGradient = Gradient(colors: [petal.baseColor, petal.tipColor])
            context.fill(transformedPath, with: .linearGradient(
                leafGradient,
                startPoint: gradientStart,
                endPoint: gradientEnd
            ))

            // Central vein line
            let veinStart = CGPoint(x: -l / 2, y: 0).applying(transform)
            let veinEnd = CGPoint(x: l / 2.2, y: 0).applying(transform)
            context.stroke(
                Path { path in
                    path.move(to: veinStart)
                    path.addLine(to: veinEnd)
                },
                with: .color(petal.tipColor.opacity(0.4)),
                lineWidth: 1.5
            )
        }
    }

    private func drawSparkles(context: GraphicsContext) {
        for sparkle in touchSparkles {
            let lifeProgress = sparkle.currentLife / sparkle.maxLife
            let alpha = max(0, min(1, 1 - lifeProgress))
            let currentSize = sparkle.size * (1 - lifeProgress * 0.4)

            let rect = CGRect(
                x: sparkle.x - currentSize / 2,
                y: sparkle.y - currentSize / 2,
                width: currentSize,
                height: currentSize
            )

            context.fill(
                Path(ellipseIn: rect),
                with: .color(sparkle.color.opacity(alpha))
            )
        }
    }

    // MARK: - Sparkle Spawning

    private func spawnSparkles(at location: CGPoint) {
        let colors: [Color] = [
            Color(red: 0.886, green: 0.953, blue: 0.925),  // Pale Mint #E2F3EC
            Color(red: 1.0, green: 0.843, blue: 0.0),       // Gold #FFD700
            Color(red: 0.302, green: 0.714, blue: 0.675)    // Teal #4DB6AC
        ]

        var rng = SystemRandomNumberGenerator()
        let newSparkles: [TouchSparkle] = (0..<12).map { _ in
            let angle = CGFloat.random(in: 0...(2 * .pi), using: &rng)
            let speed = CGFloat.random(in: 180...560, using: &rng)
            return TouchSparkle(
                x: location.x,
                y: location.y,
                vx: cos(angle) * speed,
                vy: sin(angle) * speed,
                color: colors[Int.random(in: 0..<3, using: &rng)],
                size: CGFloat.random(in: 5...17, using: &rng),
                maxLife: CGFloat.random(in: 0.35...1.05, using: &rng),
                currentLife: 0
            )
        }

        touchSparkles.append(contentsOf: newSparkles)
        HapticsManager.shared.vibrateSoftTap()
    }

    // MARK: - Animation Sequences

    private func startBackgroundAnimation() {
        // Breathing animation
        Timer.scheduledTimer(withTimeInterval: 0.033, repeats: true) { _ in
            guard startAnimation else { return }
            backgroundTime += 0.033

            // Breathing scale: 0.98 to 1.02 over 2.8s
            breatheScale = 1.0 + 0.02 * sin(backgroundTime * 2 * .pi / 2.8)

            // Central pulse: 0.9 to 1.15 over 3.5s
            centralPulseScale = 1.025 + 0.125 * sin(backgroundTime * 2 * .pi / 3.5)
            centralPulseAlpha = 0.4 + 0.15 * sin(backgroundTime * 2 * .pi / 3.5)

            // Update sparkles
            let frameRate: CGFloat = 0.033
            touchSparkles = touchSparkles.compactMap { sparkle in
                var s = sparkle
                s.currentLife += frameRate
                guard s.currentLife < s.maxLife else { return nil }
                s.x += s.vx * frameRate
                s.y += s.vy * frameRate
                return s
            }
        }
    }

    private func startSplashSequence() {
        // Initial gentle double heartbeat vibration
        HapticsManager.shared.vibrateThumpThump()

        // Start main animation
        withAnimation(.easeOut(duration: 4.0)) {
            startAnimation = true
        }

        // Sequence timing (matching Android)
        // 0ms: Animation starts, thump-thump vibration
        // 1500ms: Welcome text appears, play chime, gentle pulse
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            SoundManager.shared.playAmbientChime()
            withAnimation(.spring(dampingFraction: 0.6, blendDuration: 1.2)) {
                showWelcome = true
            }
            HapticsManager.shared.vibrateGentlePulse()
        }

        // 2500ms: STREFY text appears, medium pulse
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation(.easeInOut(duration: 1.5)) {
                showStrefy = true
            }
            HapticsManager.shared.vibrateMediumPulse()
        }

        // 4000ms: Settling pulse
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            HapticsManager.shared.vibrateSettlingPulse()
        }

        // 7000ms: Splash complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) {
            SoundManager.shared.stopAmbientChime()
            onSplashComplete()
        }
    }

    private func cleanup() {
        timer?.invalidate()
        SoundManager.shared.stopAmbientChime()
    }
}

// Random helpers
extension CGFloat {
    static func random(in range: ClosedRange<CGFloat>, using generator: inout SystemRandomNumberGenerator) -> CGFloat {
        let randomDouble = Double.random(in: Double(range.lowerBound)...Double(range.upperBound))
        return CGFloat(randomDouble)
    }
}

extension Int {
    static func random(in range: Range<Int>, using generator: inout SystemRandomNumberGenerator) -> Int {
        return .random(in: range)
    }
}
