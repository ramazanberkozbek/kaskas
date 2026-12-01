import AppKit
import SwiftUI

enum Theme {
    enum Surface {
        private static let darkCanvasLevel: CGFloat = 0.075
        private static let darkCardLevel: CGFloat = 0.115

        static func settingsCanvas(for colorScheme: ColorScheme) -> Color {
            colorScheme == .dark
                ? Color(red: darkCanvasLevel, green: darkCanvasLevel, blue: darkCanvasLevel)
                : Color(nsColor: .windowBackgroundColor)
        }

        static func settingsWindowBackground(for colorScheme: ColorScheme) -> NSColor {
            colorScheme == .dark
                ? NSColor(srgbRed: darkCanvasLevel, green: darkCanvasLevel, blue: darkCanvasLevel, alpha: 1.0)
                : NSColor.windowBackgroundColor
        }

        static func card(for colorScheme: ColorScheme) -> Color {
            colorScheme == .dark
                ? Color(red: darkCardLevel, green: darkCardLevel, blue: darkCardLevel)
                : Color(nsColor: .controlBackgroundColor)
        }

        static func cardBorder(for colorScheme: ColorScheme) -> Color {
            colorScheme == .dark
                ? Color.white.opacity(0.08)
                : Color.primary.opacity(0.07)
        }
    }

    enum Spacing {
        static let extraLarge: CGFloat = 32
    }

    enum Size {
        static let menuWidth: CGFloat = 340
        static let settingsWidth: CGFloat = 880
        static let settingsHeight: CGFloat = 640
    }
}

extension View {
    func dropdownHoverEffect() -> some View {
        modifier(DropdownHoverModifier())
    }
}

private struct DropdownHoverModifier: ViewModifier {
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.primary.opacity(colorScheme == .dark ? 0.09 : 0.06))
                    .overlay {
                        RoundedRectangle(cornerRadius: 6)
                            .strokeBorder(Color.primary.opacity(0.14), lineWidth: 1)
                    }
                    .opacity(isHovered && isEnabled ? 1 : 0)
                    .allowsHitTesting(false)
            }
            .contentShape(RoundedRectangle(cornerRadius: 6))
            .onHover { isHovered = $0 }
            .onChange(of: isEnabled) { _, enabled in
                if !enabled { isHovered = false }
            }
            .animation(.easeInOut(duration: 0.15), value: isHovered && isEnabled)
    }
}
