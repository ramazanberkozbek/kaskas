import SwiftUI

struct BreakWarningView: View {
    private let accent = Color(red: 1, green: 0.62, blue: 0.39)
    private let startAccent = Color(red: 0.25, green: 0.80, blue: 0.56)

    let endsAt: Date
    let leadTime: TimeInterval
    var pausedRemaining: TimeInterval? = nil
    var locale: Locale = AppLanguage.currentLocale
    var metrics: BreakWarningNotchMetrics = BreakWarningNotchMetrics(
        hasHardwareNotch: true,
        closedWidth: 185,
        closedHeight: 34
    )
    @ObservedObject var notchState: BreakWarningNotchState
    let onStart: () -> Void
    let onPostpone: (TimeInterval) -> Void
    let onSkip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isExpanded: Bool {
        notchState.isExpanded
    }

    private var topCornerRadius: CGFloat {
        isExpanded ? BreakWarningNotchMetrics.openedTopCornerRadius : BreakWarningNotchMetrics.closedTopCornerRadius
    }

    private var bottomCornerRadius: CGFloat {
        isExpanded ? BreakWarningNotchMetrics.openedBottomCornerRadius : BreakWarningNotchMetrics.closedBottomCornerRadius
    }

    private var currentShape: NotchShape {
        NotchShape(
            topCornerRadius: topCornerRadius,
            bottomCornerRadius: bottomCornerRadius
        )
    }

    private var notchAnimation: Animation {
        if isExpanded {
            return reduceMotion
                ? .easeOut(duration: 0.18)
                : .spring(response: 0.42, dampingFraction: 0.80, blendDuration: 0)
        } else {
            return reduceMotion
                ? .easeIn(duration: 0.15)
                : .spring(response: 0.34, dampingFraction: 0.96, blendDuration: 0)
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                countdownHeader
                    .padding(.top, metrics.topContentInset)

                expandedBody
            }
            .padding(.horizontal, topCornerRadius + BreakWarningNotchMetrics.horizontalContentPadding)
            .frame(
                width: isExpanded ? metrics.openedShapeWidth : metrics.collapsedShapeWidth,
                height: isExpanded ? metrics.openedShapeHeight : metrics.collapsedShapeHeight,
                alignment: .top
            )
            .background(.black)
            .clipShape(currentShape)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(.black)
                    .frame(height: 1)
                    .padding(.horizontal, topCornerRadius)
            }
            .overlay {
                currentShape
                    .stroke(Color.white.opacity(isExpanded ? 0.09 : 0), lineWidth: 0.75)
            }
            .shadow(color: .black.opacity(isExpanded ? 0.55 : 0), radius: 14, y: 6)
            .opacity(metrics.hasHardwareNotch ? 1 : (isExpanded ? 1 : 0))
            .animation(notchAnimation, value: notchState.phase)
        }
        .frame(width: metrics.panelSize.width, height: metrics.panelSize.height, alignment: .top)
        .preferredColorScheme(.dark)
        .environment(\.locale, locale)
    }

    private var countdownHeader: some View {
        TimelineView(.animation(minimumInterval: 1, paused: pausedRemaining != nil)) { context in
            let remaining = pausedRemaining ?? max(0, endsAt.timeIntervalSince(context.date))
            let seconds = Int(remaining.rounded(.up))
            let timeText = String(format: "%02d:%02d", seconds / 60, seconds % 60)

            Group {
                if metrics.hasHardwareNotch {
                    HStack(spacing: 0) {
                        HStack(spacing: 8) {
                            statusBadge
                            countdownLabel(timeText)
                        }
                        .frame(width: metrics.wingWidth, alignment: .leading)
                        .opacity(isExpanded ? 1 : 0)
                        .scaleEffect(isExpanded || reduceMotion ? 1 : 0.86, anchor: .trailing)

                        Color.clear
                            .frame(width: metrics.closedWidth)

                        HStack(spacing: 6) {
                            closeShortcutHint
                            WarningCloseButton(action: onSkip)
                        }
                        .frame(width: metrics.wingWidth, alignment: .trailing)
                        .opacity(isExpanded ? 1 : 0)
                        .scaleEffect(isExpanded || reduceMotion ? 1 : 0.86, anchor: .leading)
                    }
                } else {
                    HStack(spacing: 8) {
                        statusBadge
                        countdownLabel(timeText)
                        Spacer(minLength: 8)
                        HStack(spacing: 6) {
                            closeShortcutHint
                            WarningCloseButton(action: onSkip)
                        }
                    }
                    .opacity(isExpanded ? 1 : 0)
                }
            }
            .frame(height: metrics.topRowHeight)
            .allowsHitTesting(isExpanded)
        }
    }

    private var closeShortcutHint: some View {
        Text("⌥Esc")
            .font(.system(size: 11.5, weight: .medium))
            .foregroundStyle(.white.opacity(0.36))
            .accessibilityHidden(true)
    }

    private var statusBadge: some View {
        Image(systemName: pausedRemaining == nil ? "timer" : "pause.fill")
            .font(.system(size: 13.5, weight: .semibold))
            .foregroundStyle(.white.opacity(0.85))
            .frame(width: 26, height: 26)
            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.16), lineWidth: 1)
            }
            .accessibilityHidden(true)
    }

    private func countdownLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 17, weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(.white)
    }

    private var expandedBody: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(pausedRemaining == nil ? "warning.subtitle" : "warning.typingPaused")
                .font(.system(size: 14.5, weight: .regular))
                .foregroundStyle(.white.opacity(0.72))
                .lineLimit(1)
                .minimumScaleFactor(0.9)

            HStack(spacing: 10) {
                WarningActionButton(title: "warning.oneMinute", accent: accent) {
                    onPostpone(60)
                }
                WarningActionButton(title: "warning.fiveMinutes", accent: accent) {
                    onPostpone(5 * 60)
                }
                WarningActionButton(title: "warning.fifteenMinutes", accent: accent) {
                    onPostpone(15 * 60)
                }
                Spacer(minLength: 8)
                WarningActionButton(
                    title: "warning.startNow",
                    prominent: true,
                    accent: startAccent,
                    action: onStart
                )
            }
        }
        .padding(.top, 16)
        .padding(.bottom, 26)
        .frame(width: metrics.contentWidth, alignment: .leading)
        .opacity(isExpanded ? 1 : 0)
        .scaleEffect(isExpanded || reduceMotion ? 1 : 0.90, anchor: .top)
        .blur(radius: isExpanded || reduceMotion ? 0 : 4)
        .allowsHitTesting(isExpanded)
    }
}

private struct WarningCloseButton: View {
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white.opacity(isHovered ? 0.90 : 0.45))
                .frame(width: 26, height: 26)
                .background(
                    Color.white.opacity(isHovered ? 0.14 : 0.06),
                    in: Circle()
                )
                .overlay {
                    Circle()
                        .stroke(Color.white.opacity(isHovered ? 0.28 : 0.12), lineWidth: 0.5)
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .animation(.easeInOut(duration: 0.15), value: isHovered)
        .help(Text("warning.skip"))
    }
}

private struct WarningActionButton: View {
    let title: LocalizedStringKey
    var prominent: Bool = false
    let accent: Color
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundStyle(.white.opacity(prominent ? 1.0 : (isHovered ? 0.95 : 0.85)))
                .padding(.horizontal, 15)
                .frame(height: 36)
                .background(backgroundColor, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(borderColor, lineWidth: 1)
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .animation(.easeInOut(duration: 0.15), value: isHovered)
    }

    private var backgroundColor: Color {
        if prominent {
            return accent.opacity(isHovered ? 0.28 : 0.18)
        } else {
            return Color.white.opacity(isHovered ? 0.12 : 0.06)
        }
    }

    private var borderColor: Color {
        if prominent {
            return accent.opacity(isHovered ? 0.68 : 0.45)
        } else {
            return Color.white.opacity(isHovered ? 0.26 : 0.14)
        }
    }
}
