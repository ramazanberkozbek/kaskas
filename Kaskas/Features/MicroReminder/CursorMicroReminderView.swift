import SwiftUI

/// A small cursor badge with optical blinking and smooth entrance motion.
struct CursorMicroReminderView: View {
    static let panelSize = CursorPauseBadgeStyle.panelSize
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    var color: MicroReminderColor = .white
    var animated = true
    var looping = true

    var body: some View {
        FlameMascotView(mascot: .flame, color: color, size: 26,
                        animated: animated, looping: looping, blinkingOnly: true)
            .modifier(CursorPauseBadgeStyle())
            .scaleEffect(appeared || reduceMotion ? 1 : 0.82)
            .opacity(appeared ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion ? .easeOut(duration: 0.12) : .spring(response: 0.28, dampingFraction: 0.78)) {
                    appeared = true
                }
            }
            .accessibilityLabel(Text(AppLanguage.localizedString("reminder.title", locale: locale)))
    }
}
