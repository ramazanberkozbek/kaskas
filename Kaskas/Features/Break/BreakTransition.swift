import AppKit
import SwiftUI

/// Drives the reveal and dismissal animation shared by every break panel.
@MainActor
final class BreakRevealState: ObservableObject {
    enum Phase {
        case hidden
        case revealed
        case dismissing

        var isVisible: Bool { self == .revealed }

        func contentScale(reduceMotion: Bool) -> CGFloat {
            self == .hidden && !reduceMotion ? 1.06 : 1
        }

        func revealOffsetY(reduceMotion: Bool) -> CGFloat {
            self == .hidden && !reduceMotion ? 18 : 0
        }
    }

    @Published var phase: Phase = .hidden
}

enum BreakTransitionTiming {
    static let dismissDuration: TimeInterval = 0.35
}

/// Blurs the desktop behind the panel, then fades the break background in over it.
struct BreakTransitionContainer<Content: View>: View {
    @ObservedObject var revealState: BreakRevealState
    @ViewBuilder let content: () -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let phase = revealState.phase
        ZStack {
            // Blur and dim the desktop together so the sharp/blurred overlap stays brief.
            ZStack {
                DesktopBlurView()
                Color.black.opacity(0.3)
            }
            .animation(
                phase.isVisible
                    ? .easeOut(duration: 0.3)
                    : .easeIn(duration: BreakTransitionTiming.dismissDuration)
            ) { view in
                view.opacity(phase.isVisible ? 1 : 0)
            }

            content()
                .animation(
                    phase.isVisible
                        ? .easeOut(duration: 1.1).delay(0.2)
                        : .easeIn(duration: BreakTransitionTiming.dismissDuration)
                ) { view in
                    view
                        .opacity(phase.isVisible ? 1 : 0)
                        .scaleEffect(phase.contentScale(reduceMotion: reduceMotion))
                }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(\.breakRevealPhase, phase)
        .ignoresSafeArea()
    }
}

private struct DesktopBlurView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .behindWindow
        view.material = .fullScreenUI
        view.state = .active
        view.appearance = NSAppearance(named: .darkAqua)
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

private struct BreakRevealPhaseKey: EnvironmentKey {
    static let defaultValue: BreakRevealState.Phase = .revealed
}

extension EnvironmentValues {
    var breakRevealPhase: BreakRevealState.Phase {
        get { self[BreakRevealPhaseKey.self] }
        set { self[BreakRevealPhaseKey.self] = newValue }
    }
}

private struct BreakRevealModifier: ViewModifier {
    let delay: TimeInterval

    @Environment(\.breakRevealPhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .animation(
                phase.isVisible
                    ? .spring(response: 0.6, dampingFraction: 0.85).delay(delay)
                    : .easeIn(duration: BreakTransitionTiming.dismissDuration * 0.6)
            ) { view in
                view
                    .opacity(phase.isVisible ? 1 : 0)
                    .offset(y: phase.revealOffsetY(reduceMotion: reduceMotion))
            }
    }
}

extension View {
    /// Staggers a section of the break screen in after the background has appeared.
    func breakReveal(delay: TimeInterval) -> some View {
        modifier(BreakRevealModifier(delay: delay))
    }
}
