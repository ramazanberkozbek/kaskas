import SwiftUI

struct FlameMascotView: View {
    let mascot: MicroReminderMascot
    let color: MicroReminderColor
    let size: CGFloat
    let animated: Bool
    var looping: Bool = false
    var blinkingOnly: Bool = false
    let onFinished: @MainActor () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startedAt: Date?
    @State private var didFinish = false

    init(
        mascot: MicroReminderMascot,
        color: MicroReminderColor = .peach,
        size: CGFloat,
        animated: Bool,
        looping: Bool = false,
        blinkingOnly: Bool = false,
        onFinished: @escaping @MainActor () -> Void = {}
    ) {
        self.mascot = mascot
        self.color = color
        self.size = size
        self.animated = animated
        self.looping = looping
        self.blinkingOnly = blinkingOnly
        self.onFinished = onFinished
    }

    var body: some View {
        Group {
            if animated {
                TimelineView(.animation(minimumInterval: reduceMotion ? 0.25 : 1.0 / 60.0)) { context in
                    let elapsed = context.date.timeIntervalSince(startedAt ?? context.date)
                    let cycleDuration = FlameAnimationTimeline.totalDuration + 1.0
                    let activeElapsed = looping ? elapsed.truncatingRemainder(dividingBy: cycleDuration) : elapsed

                    let pose = blinkingOnly
                        ? FlameAnimationTimeline.cursorPose(at: elapsed, reduceMotion: reduceMotion, looping: looping)
                        : FlameAnimationTimeline.pose(at: activeElapsed, reduceMotion: reduceMotion)

                    artwork(pose: pose)
                        .onChange(of: pose.finished) { _, finished in
                            guard !looping, finished, !didFinish else { return }
                            didFinish = true
                            onFinished()
                        }
                }
            } else {
                artwork(pose: .init(
                    eyeOpenness: 1,
                    smileProgress: blinkingOnly ? 0 : 1,
                    breathingScale: 1,
                    appearanceScale: 1,
                    opacity: 1,
                    finished: false
                ))
            }
        }
        .frame(width: size, height: size)
        .onAppear {
            guard animated else { return }
            didFinish = false
            startedAt = Date()
        }
        .onChange(of: animated) { _, isAnimated in
            guard isAnimated else { return }
            didFinish = false
            startedAt = Date()
        }
        .onChange(of: mascot) { _, _ in
            guard animated else { return }
            didFinish = false
            startedAt = Date()
        }
        .onChange(of: color) { _, _ in
            guard animated else { return }
            didFinish = false
            startedAt = Date()
        }
    }

    private func artwork(pose: FlameAnimationTimeline.Pose) -> some View {
        let isOpticalSmall = size <= 40

        return ZStack {
            if !isOpticalSmall {
                FlameSilhouette()
                    .stroke(color.glowColor.opacity(0.10), lineWidth: size * 0.045)
                    .scaleEffect(1.035)

                FlameSilhouette()
                    .stroke(color.glowColor.opacity(0.18), lineWidth: size * 0.015)
                    .scaleEffect(1.015)
            }

            FlameCutOut(
                eyeOpenness: CGFloat(pose.eyeOpenness),
                smileProgress: CGFloat(pose.smileProgress),
                opticalSmall: isOpticalSmall
            )
            .fill(
                LinearGradient(
                    colors: color.gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                style: FillStyle(eoFill: true)
            )

            FlameAccessoryView(mascot: mascot)
        }
        .frame(width: size, height: size)
        .scaleEffect(y: CGFloat(pose.breathingScale), anchor: .bottom)
        .scaleEffect(CGFloat(pose.appearanceScale))
        .opacity(pose.opacity)
    }
}

private struct FlameAccessoryView: View {
    let mascot: MicroReminderMascot

    var body: some View {
        if mascot == .glasses {
            Canvas { context, size in
                var drawing = context
                drawing.scaleBy(x: size.width / 120, y: size.height / 120)

                let frame = Color(red: 0.19, green: 0.23, blue: 0.34)
                let highlight = Color(red: 1, green: 0.97, blue: 0.89)
                drawing.stroke(Path(ellipseIn: CGRect(x: 26, y: 68, width: 29, height: 24)),
                               with: .color(frame), lineWidth: 4)
                drawing.stroke(Path(ellipseIn: CGRect(x: 65, y: 68, width: 29, height: 24)),
                               with: .color(frame), lineWidth: 4)

                var bridge = Path()
                bridge.move(to: CGPoint(x: 54, y: 76))
                bridge.addQuadCurve(to: CGPoint(x: 66, y: 76), control: CGPoint(x: 60, y: 70))
                bridge.move(to: CGPoint(x: 27, y: 76))
                bridge.addLine(to: CGPoint(x: 19, y: 72))
                bridge.move(to: CGPoint(x: 94, y: 76))
                bridge.addLine(to: CGPoint(x: 102, y: 72))
                drawing.stroke(bridge, with: .color(frame),
                               style: StrokeStyle(lineWidth: 4, lineCap: .round))

                var shine = Path()
                shine.move(to: CGPoint(x: 31, y: 76))
                shine.addQuadCurve(to: CGPoint(x: 38, y: 71), control: CGPoint(x: 34, y: 72))
                shine.move(to: CGPoint(x: 70, y: 76))
                shine.addQuadCurve(to: CGPoint(x: 77, y: 71), control: CGPoint(x: 73, y: 72))
                drawing.stroke(shine, with: .color(highlight.opacity(0.85)),
                               style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            .accessibilityHidden(true)
        }
    }
}

nonisolated private struct FlameSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        FlameGeometry.body.applying(FlameGeometry.transform(for: rect))
    }
}

nonisolated private struct FlameCutOut: Shape {
    let eyeOpenness: CGFloat
    let smileProgress: CGFloat
    let opticalSmall: Bool

    func path(in rect: CGRect) -> Path {
        var path = FlameGeometry.body
        path.addPath(FlameGeometry.eye(centerX: 41, openness: eyeOpenness, smile: smileProgress, opticalSmall: opticalSmall))
        path.addPath(FlameGeometry.eye(centerX: 79, openness: eyeOpenness, smile: smileProgress, opticalSmall: opticalSmall))
        return path.applying(FlameGeometry.transform(for: rect))
    }
}

private enum FlameGeometry {
    // Keep this 120 × 120 contour aligned with Artwork/Mascot/Drafts/FlameFace.svg.
    nonisolated static var body: Path {
        var path = Path()
        path.move(to: CGPoint(x: 60, y: 114))
        path.addCurve(to: CGPoint(x: 18.6, y: 82), control1: CGPoint(x: 35.2, y: 114), control2: CGPoint(x: 19.2, y: 101.5))
        path.addCurve(to: CGPoint(x: 35.6, y: 44.5), control1: CGPoint(x: 18.1, y: 68.2), control2: CGPoint(x: 24, y: 57.4))
        path.addCurve(to: CGPoint(x: 46.7, y: 5.5), control1: CGPoint(x: 44.9, y: 34.1), control2: CGPoint(x: 49.1, y: 22.6))
        path.addCurve(to: CGPoint(x: 68.4, y: 42.6), control1: CGPoint(x: 62.8, y: 14.7), control2: CGPoint(x: 69.8, y: 27.6))
        path.addCurve(to: CGPoint(x: 90.5, y: 22.3), control1: CGPoint(x: 73.8, y: 33), control2: CGPoint(x: 81.8, y: 25.7))
        path.addCurve(to: CGPoint(x: 98.1, y: 49.2), control1: CGPoint(x: 87.7, y: 34.3), control2: CGPoint(x: 91.7, y: 41))
        path.addCurve(to: CGPoint(x: 102.7, y: 81.6), control1: CGPoint(x: 105.1, y: 58.2), control2: CGPoint(x: 106.2, y: 69.5))
        path.addCurve(to: CGPoint(x: 60, y: 114), control1: CGPoint(x: 96.9, y: 101.5), control2: CGPoint(x: 81.7, y: 114))
        path.closeSubpath()
        return path
    }

    nonisolated static func transform(for rect: CGRect) -> CGAffineTransform {
        CGAffineTransform(
            a: rect.width / 120, b: 0,
            c: 0, d: rect.height / 120,
            tx: rect.minX, ty: rect.minY
        )
    }

    nonisolated static func eye(centerX: CGFloat, openness: CGFloat, smile: CGFloat, opticalSmall: Bool = false) -> Path {
        let centerY: CGFloat = 79
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: centerX + x, y: centerY + (y - centerY) * openness)
        }
        func blend(_ open: CGPoint, _ happy: CGPoint) -> CGPoint {
            CGPoint(
                x: open.x + (happy.x - open.x) * smile,
                y: open.y + (happy.y - open.y) * smile
            )
        }

        let halfWidth: CGFloat = opticalSmall ? 6.2 : 4.5
        let halfHeight: CGFloat = opticalSmall ? 7.5 : 6.0
        let ctrlX = halfWidth * (2.5 / 4.5)
        let ctrlY = halfHeight * 0.55

        let open = [
            point(-halfWidth, centerY), point(-halfWidth, centerY - ctrlY), point(-ctrlX, centerY - halfHeight), point(0, centerY - halfHeight),
            point(ctrlX, centerY - halfHeight), point(halfWidth, centerY - ctrlY), point(halfWidth, centerY),
            point(halfWidth, centerY + ctrlY), point(ctrlX, centerY + halfHeight), point(0, centerY + halfHeight),
            point(-ctrlX, centerY + halfHeight), point(-halfWidth, centerY + ctrlY)
        ]
        let happy = [
            CGPoint(x: centerX - 8, y: 81), CGPoint(x: centerX - 7, y: 76.5),
            CGPoint(x: centerX - 4, y: 74), CGPoint(x: centerX, y: 74),
            CGPoint(x: centerX + 4, y: 74), CGPoint(x: centerX + 7, y: 76.5),
            CGPoint(x: centerX + 8, y: 81), CGPoint(x: centerX + 6, y: 83),
            CGPoint(x: centerX + 3, y: 78.5), CGPoint(x: centerX, y: 78.5),
            CGPoint(x: centerX - 3, y: 78.5), CGPoint(x: centerX - 6, y: 83)
        ]
        let points = zip(open, happy).map(blend)

        var path = Path()
        path.move(to: points[0])
        path.addCurve(to: points[3], control1: points[1], control2: points[2])
        path.addCurve(to: points[6], control1: points[4], control2: points[5])
        path.addCurve(to: points[9], control1: points[7], control2: points[8])
        path.addCurve(to: points[0], control1: points[10], control2: points[11])
        path.closeSubpath()
        return path
    }
}
