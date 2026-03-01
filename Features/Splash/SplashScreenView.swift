import SwiftUI

struct SplashScreenView: View {
    @State private var iconScale: CGFloat = 0.3
    @State private var iconOpacity: Double = 0
    @State private var arrowTrim: CGFloat = 0
    @State private var dollarOpacity: Double = 0
    @State private var textOffset: CGFloat = 20
    @State private var textOpacity: Double = 0
    @State private var shadowOffset: CGFloat = 0

    let onFinished: () -> Void

    private let reduceMotion = UIAccessibility.isReduceMotionEnabled

    var body: some View {
        ZStack {
            Color.neuBackground
                .ignoresSafeArea()

            VStack(spacing: NeuDesign.spacingLG) {
                // App Icon
                appIconView
                    .scaleEffect(iconScale)
                    .opacity(iconOpacity)

                // App Name
                VStack(spacing: NeuDesign.spacingXS) {
                    Text("SubTrack")
                        .font(.spaceMono(size: 28, weight: .bold))
                        .foregroundStyle(Color.neuText)

                    Text("Subscription Tracker")
                        .font(.neuCaption)
                        .foregroundStyle(Color.neuTextSecondary)
                }
                .offset(y: textOffset)
                .opacity(textOpacity)
            }
        }
        .task {
            await runAnimation()
        }
    }

    // MARK: - App Icon View

    private var appIconView: some View {
        ZStack {
            // Shadow layer
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.neuText)
                .frame(width: 120, height: 120)
                .offset(x: shadowOffset, y: shadowOffset)

            // Main icon background
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.neuPrimary)
                .frame(width: 120, height: 120)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color.neuText, lineWidth: 3)
                )

            // Circular arrow (recurring/subscription symbol)
            CircularArrowShape()
                .trim(from: 0, to: arrowTrim)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .frame(width: 56, height: 56)

            // Arrow head
            ArrowHeadShape()
                .fill(Color.white)
                .frame(width: 14, height: 14)
                .offset(x: 22, y: -17)
                .opacity(arrowTrim > 0.9 ? 1 : 0)

            // Dollar sign in center
            Text("$")
                .font(.spaceMono(size: 26, weight: .bold))
                .foregroundStyle(Color.white)
                .opacity(dollarOpacity)
        }
    }

    // MARK: - Animation

    @MainActor
    private func runAnimation() async {
        if reduceMotion {
            iconScale = 1.0
            iconOpacity = 1.0
            arrowTrim = 1.0
            dollarOpacity = 1.0
            textOffset = 0
            textOpacity = 1.0
            shadowOffset = 4

            try? await Task.sleep(for: .seconds(1.0))
            onFinished()
            return
        }

        // Phase 1: Icon appears with spring
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            iconScale = 1.0
            iconOpacity = 1.0
            shadowOffset = 4
        }

        try? await Task.sleep(for: .seconds(0.3))

        // Phase 2: Circular arrow draws
        withAnimation(.easeInOut(duration: 0.6)) {
            arrowTrim = 1.0
        }

        try? await Task.sleep(for: .seconds(0.4))

        // Phase 3: Dollar sign fades in
        withAnimation(.easeIn(duration: 0.25)) {
            dollarOpacity = 1.0
        }

        try? await Task.sleep(for: .seconds(0.15))

        // Phase 4: Text slides up
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            textOffset = 0
            textOpacity = 1.0
        }

        // Wait then finish
        try? await Task.sleep(for: .seconds(1.0))
        onFinished()
    }
}

// MARK: - Circular Arrow Shape

private struct CircularArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2

        // Draw a ~300 degree arc (leaving a gap for the arrow head)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(-60),
            endAngle: .degrees(220),
            clockwise: false
        )

        return path
    }
}

// MARK: - Arrow Head Shape

private struct ArrowHeadShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Small triangle pointing right-up
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + rect.height * 0.3))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()

        return path
    }
}

// MARK: - Static Icon (for export/reference)

struct AppIconView: View {
    var size: CGFloat = 1024

    var body: some View {
        let cornerRadius = size * 0.225
        let borderWidth = size * 0.025
        let shadowOff = size * 0.033
        let arrowSize = size * 0.45
        let arrowStroke = size * 0.042

        ZStack {
            // Shadow
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color(hex: "1A1A2E"))
                .frame(width: size, height: size)
                .offset(x: shadowOff, y: shadowOff)

            // Background
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color(hex: "FF8A50"))
                .frame(width: size, height: size)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(Color(hex: "1A1A2E"), lineWidth: borderWidth)
                )

            // Circular arrow
            CircularArrowShape()
                .stroke(Color.white, style: StrokeStyle(lineWidth: arrowStroke, lineCap: .round))
                .frame(width: arrowSize, height: arrowSize)

            // Arrow head
            ArrowHeadShape()
                .fill(Color.white)
                .frame(width: size * 0.11, height: size * 0.11)
                .offset(x: size * 0.18, y: size * -0.14)

            // Dollar sign
            Text("$")
                .font(.system(size: size * 0.22, weight: .bold, design: .monospaced))
                .foregroundStyle(Color.white)
        }
        .frame(width: size + shadowOff, height: size + shadowOff)
    }
}

#Preview("Splash Screen") {
    SplashScreenView(onFinished: {})
}

#Preview("App Icon") {
    AppIconView(size: 200)
        .padding(40)
        .background(Color(hex: "FFF8E7"))
}
