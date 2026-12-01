import SwiftUI

enum SettingsPageLayout {
    static let horizontalInset: CGFloat = 24
    static let topInset: CGFloat = 32
    static let bottomInset: CGFloat = 24
    static let sectionSpacing: CGFloat = 24
    static let cardInset: CGFloat = 16
}

extension View {
    func settingsPageContent() -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, SettingsPageLayout.horizontalInset)
            .padding(.top, SettingsPageLayout.topInset)
            .padding(.bottom, SettingsPageLayout.bottomInset)
    }

    func settingsCard(cornerRadius: CGFloat = 14) -> some View {
        modifier(SettingsCardModifier(cornerRadius: cornerRadius))
    }
}

private struct SettingsCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .labeledContentStyle(SettingsLabeledContentStyle())
            .background(
                Theme.Surface.card(for: colorScheme),
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Theme.Surface.cardBorder(for: colorScheme), lineWidth: 1)
                    .allowsHitTesting(false)
            )
    }
}

private struct SettingsLabeledContentStyle: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 16) {
            configuration.label
            Spacer(minLength: 12)
            configuration.content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Shared text styles for category names and actions, including native button labels.
enum CategorySettingsTypography {
    static let label = Font.system(size: 13, weight: .medium)
    static let body = Font.system(size: 13)
    static let secondary = Font.system(size: 12)
}
