import AppKit
import SwiftUI

struct GeneralSettingsView: View {
    let controller: SessionController
    @AppStorage(DeveloperPreferences.Key.isEnabled) private var isDeveloperModeEnabled = false
    @State private var versionClickCount = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SettingsPageLayout.sectionSpacing) {
                SettingsPaneHeader(title: "settings.sidebar.general")

                settingsSection("settings.theme.section") {
                    AppearanceSettingsPicker(selection: appAppearance)
                        .padding(.horizontal, SettingsPageLayout.cardInset)
                        .padding(.vertical, 13)
                }

                settingsSection("settings.language.section") {
                    LabeledContent("settings.language.title") {
                        SettingsMenuPicker(
                            title: "settings.language.title",
                            selection: appLanguage,
                            selectedLabel: Text(controller.configuration.appLanguage.displayName)
                        ) {
                            ForEach(AppLanguage.allCases) { language in
                                languageOptionRow(for: language).tag(language)
                            }
                        }
                    }
                    .padding(.horizontal, SettingsPageLayout.cardInset)
                    .padding(.vertical, 11)
                }

                settingsSection("settings.startup.section") {
                    VStack(alignment: .leading, spacing: 10) {
                        toggleRow(
                            title: "settings.startup.enabled",
                            subtitle: "settings.startup.description",
                            isOn: launchAtLogin
                        )
                        if controller.launchAtLogin.requiresApproval {
                            Divider()
                            Text("settings.startup.approval")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                            Button("settings.startup.openSystemSettings") {
                                controller.launchAtLogin.openSystemSettings()
                            }
                        }
                        if controller.launchAtLogin.updateFailed {
                            Divider()
                            Text("settings.startup.error")
                                .font(.callout)
                                .foregroundStyle(.red)
                        }
                    }
                    .padding(.horizontal, SettingsPageLayout.cardInset)
                    .padding(.vertical, 13)
                }

                settingsSection("settings.dock.section") {
                    toggleRow(
                        title: "settings.dock.enabled",
                        subtitle: "settings.dock.description",
                        isOn: showInDock
                    )
                    .padding(.horizontal, SettingsPageLayout.cardInset)
                    .padding(.vertical, 13)
                }

                MenuBarAppearanceSettingsView(controller: controller)

                settingsSection("settings.protection.section") {
                    ProtectionSettingsCardsView(controller: controller)
                        .padding(.horizontal, SettingsPageLayout.cardInset)
                        .padding(.vertical, 12)
                }

                settingsSection("settings.idle.section") {
                    VStack(alignment: .leading, spacing: 0) {
                        IdleDetectionTriggerRow(isEnabled: idleDetectionEnabled)
                            .padding(.horizontal, SettingsPageLayout.cardInset)
                            .padding(.vertical, 13)
                        if controller.configuration.idleDetectionEnabled {
                            Divider()
                                .padding(.horizontal, SettingsPageLayout.cardInset)
                            SettingsDurationRow(
                                title: "settings.idle.threshold",
                                subtitle: "settings.idle.threshold.description",
                                selection: idleThreshold,
                                options: [1, 3, 5, 10].map { TimeInterval($0 * 60) }
                            )
                            .padding(.horizontal, SettingsPageLayout.cardInset)
                            .padding(.vertical, 13)
                        }
                    }
                }

                HStack {
                    Text(appVersionText)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(.tertiary)
                    Spacer()
                }
                .padding(.top, 4)
                .contentShape(Rectangle())
                .onTapGesture {
                    versionClickCount += 1
                    if versionClickCount >= 5 {
                        versionClickCount = 0
                        withAnimation {
                            isDeveloperModeEnabled.toggle()
                        }
                    }
                }
            }
            .settingsPageContent()
        }
        .scrollIndicators(.hidden)
        .onAppear { controller.launchAtLogin.refresh() }
    }

    private func settingsSection<Content: View>(
        _ title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(title)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .settingsCard()
        }
    }

    private func toggleRow(
        title: LocalizedStringKey,
        subtitle: LocalizedStringKey,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                Text(subtitle)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Toggle(title, isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
    }

    private var appVersionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return "Kaskas v\(version)"
    }

    private func sectionHeader(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.primary)
            .textCase(nil)
    }

    private var appAppearance: Binding<AppAppearance> {
        Binding {
            controller.configuration.appAppearance
        } set: { appearance in
            var configuration = controller.configuration
            configuration.appAppearance = appearance
            controller.updateConfiguration(configuration)
        }
    }

    private var appLanguage: Binding<AppLanguage> {
        Binding {
            controller.configuration.appLanguage
        } set: { language in
            var configuration = controller.configuration
            configuration.appLanguage = language
            controller.updateConfiguration(configuration)
        }
    }

    private func languageOptionRow(for language: AppLanguage) -> some View {
        Label {
            Text(language.displayName)
        } icon: {
            languageFlagImage(for: language.rawValue)
                .renderingMode(.original)
        }
    }

    private var showInDock: Binding<Bool> {
        Binding {
            controller.configuration.showInDock
        } set: { enabled in
            var configuration = controller.configuration
            configuration.showInDock = enabled
            controller.updateConfiguration(configuration)
        }
    }

    private var launchAtLogin: Binding<Bool> {
        Binding {
            controller.launchAtLogin.isEnabled
        } set: { enabled in
            controller.launchAtLogin.setEnabled(enabled)
        }
    }

    private var idleDetectionEnabled: Binding<Bool> {
        Binding {
            controller.configuration.idleDetectionEnabled
        } set: { enabled in
            var configuration = controller.configuration
            configuration.idleDetectionEnabled = enabled
            controller.updateConfiguration(configuration)
        }
    }

    private var idleThreshold: Binding<TimeInterval> {
        Binding {
            controller.configuration.idleThreshold
        } set: { duration in
            var configuration = controller.configuration
            configuration.idleThreshold = duration
            controller.updateConfiguration(configuration)
        }
    }
}

// MARK: - Idle Detection Row

private struct IdleDetectionTriggerRow: View {
    @Binding var isEnabled: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("settings.idle.enabled")
                Text("settings.idle.description")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Toggle("settings.idle.enabled", isOn: $isEnabled)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
        }
    }
}
