import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct FocusSettingsView: View {
    let controller: SessionController
    @State private var wallpaperImportTask: Task<Void, Never>?
    @Environment(\.colorScheme) private var colorScheme
    private let focusDurations: [TimeInterval] = [15, 20, 25, 30, 45, 60].map { $0 * 60 }
    private let breakDurations: [TimeInterval] = [1, 3, 5, 10].map { $0 * 60 }
    private let longBreakDurations: [TimeInterval] = [5, 10, 15, 30].map { $0 * 60 }
    private let snoozeDurations: [TimeInterval] = [3, 5, 10, 15].map { $0 * 60 }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: SettingsPageLayout.sectionSpacing) {
                    SettingsPaneHeader(title: "settings.sidebar.focus")

                    VStack(alignment: .leading, spacing: 12) {
                        sectionHeading(
                            "settings.schedule.title",
                            subtitle: "settings.nextCycle.note"
                        )

                    VStack(spacing: 0) {
                        durationRow(
                            "settings.focusDuration",
                            subtitle: "settings.focusDuration.description",
                            selection: binding(for: \.focusDuration),
                            options: focusDurations
                        )

                        rowDivider

                        durationRow(
                            "settings.breakDuration",
                            subtitle: "settings.breakDuration.description",
                            selection: binding(for: \.breakDuration),
                            options: breakDurations
                        )

                        rowDivider

                        durationRow(
                            "settings.snoozeDuration",
                            subtitle: "settings.snoozeDuration.description",
                            selection: binding(for: \.snoozeDuration),
                            options: snoozeDurations
                        )

                        rowDivider

                        settingRow(
                            "settings.longBreak.enabled",
                            subtitle: "settings.longBreak.description"
                        ) {
                            Toggle("settings.longBreak.enabled", isOn: binding(for: \.longBreakEnabled))
                                .labelsHidden()
                                .toggleStyle(.switch)
                        }

                        if controller.configuration.longBreakEnabled {
                            rowDivider

                            settingRow(
                                "settings.longBreak.frequency",
                                subtitle: "settings.longBreak.frequency.description"
                            ) {
                                SettingsMenuPicker(
                                    title: "settings.longBreak.frequency",
                                    selection: binding(for: \.longBreakFrequency),
                                    selectedLabel: controller.configuration.longBreakFrequency == 1
                                        ? Text("Her molada")
                                        : Text("\(controller.configuration.longBreakFrequency) molada bir")
                                ) {
                                    ForEach(1...10, id: \.self) { frequency in
                                        if frequency == 1 {
                                            Text("Her molada").tag(frequency)
                                        } else {
                                            Text("\(frequency) molada bir").tag(frequency)
                                        }
                                    }
                                }
                            }

                            rowDivider

                            durationRow(
                                "settings.longBreak.duration",
                                subtitle: "settings.longBreak.duration.description",
                                selection: binding(for: \.longBreakDuration),
                                options: longBreakDurations
                            )
                        }

                        rowDivider

                        HStack(spacing: 6) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 11))
                            Text("settings.nextCycle.note")
                                .font(.system(size: 11.5))
                            Spacer()
                        }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, SettingsPageLayout.cardInset)
                        .padding(.vertical, 10)
                    }
                    .background(cardBackground, in: RoundedRectangle(cornerRadius: 16))
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading("settings.alerts.preview")

                    BreakMiniPreviewCard(
                        configuration: controller.configuration,
                        onFullscreen: { controller.previewBreak() }
                    )
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading(
                        "settings.breakAppearance.sectionTitle",
                        subtitle: "settings.breakAppearance.sectionSubtitle"
                    )

                    VStack(alignment: .leading, spacing: 0) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                WallpaperChoiceThumbnail(
                                    background: .emeraldAurora,
                                    title: "settings.breakAppearance.emeraldAurora",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.emeraldAurora) }
                                ) {
                                    Image("BreakEmeraldAurora")
                                        .resizable()
                                        .scaledToFill()
                                }

                                WallpaperChoiceThumbnail(
                                    background: .cosmic,
                                    title: "settings.breakAppearance.cosmic",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.cosmic) }
                                ) {
                                    Image("BreakCosmic")
                                        .resizable()
                                        .scaledToFill()
                                }

                                WallpaperChoiceThumbnail(
                                    background: .goldenShore,
                                    title: "settings.breakAppearance.goldenShore",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.goldenShore) }
                                ) {
                                    Image("BreakGoldenShore")
                                        .resizable()
                                        .scaledToFill()
                                }

                                WallpaperChoiceThumbnail(
                                    background: .alpineGlow,
                                    title: "settings.breakAppearance.alpineGlow",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.alpineGlow) }
                                ) {
                                    Image("BreakAlpineGlow")
                                        .resizable()
                                        .scaledToFill()
                                }

                                WallpaperChoiceThumbnail(
                                    background: .oceanGlow,
                                    title: "settings.breakAppearance.oceanGlow",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.oceanGlow) }
                                ) {
                                    Image("BreakOceanGlow")
                                        .resizable()
                                        .scaledToFill()
                                }

                                WallpaperChoiceThumbnail(
                                    background: .solarCorona,
                                    title: "settings.breakAppearance.solarCorona",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.solarCorona) }
                                ) {
                                    Image("BreakSolarCorona")
                                        .resizable()
                                        .scaledToFill()
                                }

                                WallpaperChoiceThumbnail(
                                    background: .obsidianSilk,
                                    title: "settings.breakAppearance.obsidianSilk",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.obsidianSilk) }
                                ) {
                                    Image("BreakObsidianSilk")
                                        .resizable()
                                        .scaledToFill()
                                }

                                WallpaperChoiceThumbnail(
                                    background: .darkPrism,
                                    title: "settings.breakAppearance.darkPrism",
                                    selectedBackground: controller.configuration.breakBackground,
                                    onSelect: { updateBackground(.darkPrism) }
                                ) {
                                    Image("BreakDarkPrism")
                                        .resizable()
                                        .scaledToFill()
                                }

                                CustomWallpaperChoiceThumbnail(
                                    customPath: controller.configuration.customWallpaperPath,
                                    isSelected: controller.configuration.breakBackground == .custom,
                                    onSelect: {
                                        if controller.configuration.customWallpaperPath != nil {
                                             updateBackground(.custom)
                                        } else {
                                            chooseCustomWallpaper()
                                        }
                                    },
                                    onPickNew: { chooseCustomWallpaper() }
                                )
                            }
                            .padding(SettingsPageLayout.cardInset)
                        }
                    }
                    .background(cardBackground, in: RoundedRectangle(cornerRadius: 16))
                }

                VStack(alignment: .leading, spacing: 12) {
                    sectionHeading(
                        "settings.breakLayout.title",
                        subtitle: "settings.breakLayout.subtitle"
                    )

                    VStack(spacing: 0) {
                        settingRow("settings.breakLayout.choice") {
                            BreakLayoutSegmentedPicker(selection: breakLayoutBinding)
                        }

                        rowDivider

                        settingRow("settings.breakTimerStyle.choice") {
                            BreakTimerStyleSegmentedPicker(selection: binding(for: \.breakTimerStyle))
                        }
                    }
                    .background(cardBackground, in: RoundedRectangle(cornerRadius: 16))
                }

                ActiveHoursSettingsCard(controller: controller)
                    .id("activeHours")
            }
            .settingsPageContent()
        }
        .scrollIndicators(.hidden)
        .background(colorScheme == .dark
            ? Color(red: 0.075, green: 0.075, blue: 0.075)
            : Color(nsColor: .windowBackgroundColor))
        .onChange(of: controller.targetSettingsSection, initial: true) { _, section in
            if section == "activeHours" {
                DispatchQueue.main.async {
                    withAnimation {
                        proxy.scrollTo("activeHours", anchor: .top)
                    }
                    controller.targetSettingsSection = nil
                }
            }
        }
    }
    .onDisappear {
        wallpaperImportTask?.cancel()
        wallpaperImportTask = nil
    }
}

    // MARK: - Helper Row and Header Views

    private func sectionHeading(_ title: LocalizedStringKey, subtitle: LocalizedStringKey? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)

            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var cardBackground: Color {
        colorScheme == .dark
            ? Color(red: 0.115, green: 0.115, blue: 0.115)
            : Color(nsColor: .controlBackgroundColor)
    }

    private var rowDivider: some View {
        Divider().padding(.horizontal, SettingsPageLayout.cardInset)
    }

    private func settingRow<Control: View>(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        @ViewBuilder control: () -> Control
    ) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(.primary)

                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 16)

            control()
        }
        .frame(minHeight: 56)
        .padding(.horizontal, SettingsPageLayout.cardInset)
        .padding(.vertical, 6)
    }

    private func durationRow(
        _ title: LocalizedStringKey,
        subtitle: LocalizedStringKey? = nil,
        selection: Binding<TimeInterval>,
        options: [TimeInterval]
    ) -> some View {
        settingRow(title, subtitle: subtitle) {
            SettingsDurationPicker(
                title: title,
                selection: selection,
                options: options
            )
        }
    }

    // MARK: - Background & Wallpaper Operations

    private func updateBackground(_ background: BreakBackground) {
        var configuration = controller.configuration
        configuration.breakBackground = background
        controller.updateConfiguration(configuration)
    }

    private func chooseCustomWallpaper() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.image]
        panel.prompt = String(localized: "Seç")
        panel.message = String(localized: "settings.breakAppearance.chooseImageMessage", defaultValue: "Mola ekranı için bir arka plan görseli seçin")

        if panel.runModal() == .OK, let url = panel.url {
            wallpaperImportTask?.cancel()
            wallpaperImportTask = Task {
                do {
                    try await controller.setCustomWallpaper(from: url)
                } catch is CancellationError {
                    // A newer import superseded this selection.
                } catch {
                    guard !Task.isCancelled else { return }
                    let alert = NSAlert()
                    alert.alertStyle = .warning
                    alert.messageText = localizedString("settings.wallpaper.copyFailed", locale: controller.locale)
                    alert.informativeText = localizedString("settings.wallpaper.copyFailed.description", locale: controller.locale)
                    alert.runModal()
                }
            }
        }
    }

    // MARK: - Formatters & Bindings

    private var breakLayoutBinding: Binding<BreakLayout> {
        Binding {
            controller.configuration.breakLayout
        } set: { newLayout in
            withAnimation(.easeInOut(duration: 0.2)) {
                var configuration = controller.configuration
                configuration.breakLayout = newLayout
                controller.updateConfiguration(configuration)
            }
        }
    }

    private func binding<Value>(
        for keyPath: WritableKeyPath<FocusConfiguration, Value>
    ) -> Binding<Value> {
        Binding {
            controller.configuration[keyPath: keyPath]
        } set: { newValue in
            var configuration = controller.configuration
            configuration[keyPath: keyPath] = newValue
            controller.updateConfiguration(configuration)
        }
    }
}

// MARK: - Reusable Segmented Controls

struct SettingsSegmentContainer<Content: View>: View {
    let accessibilityLabel: LocalizedStringKey
    let width: CGFloat
    @ViewBuilder let content: () -> Content
    @Environment(\.colorScheme) private var colorScheme

    init(
        accessibilityLabel: LocalizedStringKey,
        width: CGFloat = 216,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.accessibilityLabel = accessibilityLabel
        self.width = width
        self.content = content
    }

    var body: some View {
        HStack(spacing: 0) {
            content()
        }
        .padding(2.5)
        .frame(width: width, height: 30)
        .background {
            RoundedRectangle(cornerRadius: 8)
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(colorScheme == .dark ? Color.white.opacity(0.1) : Color.black.opacity(0.08), lineWidth: 0.5)
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(accessibilityLabel))
    }
}

struct SettingsSegmentButton<Selection: Equatable, Icon: View>: View {
    @Binding var selection: Selection
    let value: Selection
    let title: LocalizedStringKey
    @ViewBuilder let icon: (Bool) -> Icon
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let isSelected = selection == value
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selection = value
            }
        } label: {
            HStack(spacing: 5.5) {
                icon(isSelected)
                Text(title)
                    .font(.system(size: 11.5, weight: isSelected ? .semibold : .regular))
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? Color.primary : Color.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 5.5)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.18) : Color.white)
                        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.3 : 0.12), radius: 1.5, y: 0.5)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

// MARK: - Break Layout Segmented Picker

struct BreakLayoutSegmentedPicker: View {
    @Binding var selection: BreakLayout

    var body: some View {
        SettingsSegmentContainer(accessibilityLabel: "settings.breakLayout.choice", width: 312) {
            SettingsSegmentButton(selection: $selection, value: .horizon, title: "settings.breakLayout.horizon") { _ in
                Image(systemName: "sun.horizon")
                    .font(.system(size: 11.5, weight: .medium))
            }
            SettingsSegmentButton(selection: $selection, value: .gentleBar, title: "settings.breakLayout.gentleBar") { _ in
                Image(systemName: "dock.rectangle")
                    .font(.system(size: 11.5, weight: .medium))
            }
            SettingsSegmentButton(selection: $selection, value: .minimal, title: "settings.breakLayout.minimal") { _ in
                Image(systemName: "rectangle.center.inset.filled")
                    .font(.system(size: 11.5, weight: .medium))
            }
        }
    }
}

// MARK: - Break Timer Style Segmented Picker

struct BreakTimerStyleSegmentedPicker: View {
    @Binding var selection: BreakTimerStyle

    var body: some View {
        SettingsSegmentContainer(accessibilityLabel: "settings.breakTimerStyle.choice") {
            SettingsSegmentButton(selection: $selection, value: .standard, title: "settings.breakTimerStyle.standard") { _ in
                Image(systemName: "textformat.123")
                    .font(.system(size: 11, weight: .medium))
            }
            SettingsSegmentButton(selection: $selection, value: .tamga, title: "settings.breakTimerStyle.tamga") { isSelected in
                TamgaGlyphView(
                    value: 0xFFFF,
                    strokeColor: isSelected ? .primary : .secondary,
                    strokeWidth: 0.75,
                    showSubdivisions: false,
                    showGuides: false,
                    glowRadius: 0
                )
                .frame(width: 11, height: 14)
            }
        }
    }
}

// MARK: - Live Break Preview Card

struct BreakMiniPreviewCard: View {
    let configuration: FocusConfiguration
    let onFullscreen: () -> Void

    @State private var simulatedSeconds: Int = 20
    @State private var isCountdownRunning: Bool = false
    @State private var countdownTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            BreakBackgroundView(
                background: configuration.breakBackground,
                customWallpaperPath: configuration.customWallpaperPath
            )

            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    TimelineView(.everyMinute) { context in
                        miniClockHeader(now: context.date)
                    }

                    HStack(alignment: .center, spacing: 6) {
                        Text("settings.breakAppearance.livePreview")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.92))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 6))
                            .overlay {
                                RoundedRectangle(cornerRadius: 6)
                                    .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                            }

                        Spacer()

                        Button(action: toggleCountdownSimulation) {
                            Image(systemName: isCountdownRunning ? "pause.fill" : "play.fill")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 12, height: 12)
                                .padding(6)
                                .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 6))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 6)
                                        .strokeBorder(isCountdownRunning ? Color.white.opacity(0.35) : Color.white.opacity(0.12), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isCountdownRunning ? Text("settings.breakTimerStyle.pause") : Text("settings.breakTimerStyle.play"))

                        Button(action: onFullscreen) {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 12, height: 12)
                                .padding(6)
                                .background(Color.black.opacity(0.48), in: RoundedRectangle(cornerRadius: 6))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 6)
                                        .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("settings.breakAppearance.fullscreenPreview"))
                    }
                }
                .padding(.horizontal, SettingsPageLayout.cardInset)
                .padding(.top, 14)

                switch configuration.breakLayout {
                case .gentleBar:
                    Spacer()

                    HStack(alignment: .bottom, spacing: 16) {
                        miniHeader(alignment: .leading, spacing: 3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .multilineTextAlignment(.leading)

                        VStack(alignment: .trailing, spacing: 6) {
                            miniTimerDisplay(fontSize: 30, tamgaHeight: 68)
                            miniActionButtons
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 18)

                case .horizon:
                    miniHorizonContent(showsText: true)

                case .minimal:
                    miniHorizonContent(showsText: false)
                }
            }
        }
        .frame(height: 330)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
        .onDisappear {
            countdownTask?.cancel()
            countdownTask = nil
        }
    }

    private func toggleCountdownSimulation() {
        if isCountdownRunning {
            isCountdownRunning = false
            countdownTask?.cancel()
            countdownTask = nil
        } else {
            if simulatedSeconds <= 0 {
                simulatedSeconds = 20
            }
            isCountdownRunning = true
            countdownTask = Task { @MainActor in
                while !Task.isCancelled && simulatedSeconds > 0 {
                    try? await Task.sleep(for: .seconds(1))
                    guard !Task.isCancelled else { break }
                    withAnimation(.snappy(duration: 0.35)) {
                        simulatedSeconds -= 1
                    }
                }
                isCountdownRunning = false
            }
        }
    }

    @ViewBuilder
    private func miniHorizonContent(showsText: Bool) -> some View {
        Spacer(minLength: 10)

        VStack(spacing: 12) {
            if showsText {
                miniHeader(alignment: .center, spacing: 4)
            }
            miniTimerDisplay(fontSize: 32, tamgaHeight: 84)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)

        Spacer(minLength: 10)

        miniActionButtons
            .padding(.bottom, 18)
    }

    private func miniHeader(alignment: HorizontalAlignment = .leading, spacing: CGFloat) -> some View {
        VStack(alignment: alignment, spacing: spacing) {
            Text("break.title")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(2)
                .shadow(color: .black.opacity(0.4), radius: 4, y: 1)

            Text("break.message")
                .font(.system(size: 9.5, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(2)
                .shadow(color: .black.opacity(0.35), radius: 3, y: 1)
        }
    }

    private var miniActionButtons: some View {
        HStack(spacing: 5) {
            miniPill(title: "break.snooze", icon: "clock")
            miniPill(title: "break.skip", icon: "forward.fill")
                .overlay(alignment: .bottom) {
                    Text(verbatim: "esc")
                        .font(.system(size: 6, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.36))
                        .padding(.horizontal, 3.5)
                        .padding(.vertical, 1)
                        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 2.5, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                                .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
                        }
                        .shadow(color: .black.opacity(0.15), radius: 1.5, y: 0.5)
                        .fixedSize()
                        .alignmentGuide(.bottom) { dimensions in
                            dimensions[.top] - 3.5
                        }
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            miniPill(title: "break.lockScreen", icon: "lock.fill")
        }
    }

    @ViewBuilder
    private func miniTimerDisplay(fontSize: CGFloat, tamgaHeight: CGFloat) -> some View {
        switch configuration.breakTimerStyle {
        case .standard:
            Text(String(format: "%02d:%02d", simulatedSeconds / 60, simulatedSeconds % 60))
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.4), radius: 5, y: 2)

        case .tamga:
            TamgaGlyphView(
                value: simulatedSeconds,
                strokeColor: .white,
                showSubdivisions: true,
                showGuides: true,
                glowRadius: 7
            )
            .frame(height: tamgaHeight)
        }
    }

    private func miniClockHeader(now: Date) -> some View {
        let locale = configuration.appLanguage.locale
        return VStack(spacing: 2) {
            Text(now, format: .dateTime.hour().minute().locale(locale))
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)

            Text(now, format: .dateTime.weekday(.wide).day().month(.abbreviated).locale(locale))
                .font(.system(size: 9.5, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
                .tracking(0.4)
                .lineLimit(1)
        }
        .shadow(color: .black.opacity(0.3), radius: 4, y: 1)
        .accessibilityElement(children: .combine)
    }

    private func miniPill(title: LocalizedStringKey, icon: String) -> some View {
        HStack(spacing: 3.5) {
            Image(systemName: icon)
                .font(.system(size: 7.5, weight: .bold))
            Text(title)
                .font(.system(size: 8, weight: .semibold, design: .rounded))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 7)
        .padding(.vertical, 3.5)
        .background(Color.black.opacity(0.42), in: Capsule())
        .overlay {
            Capsule().stroke(.white.opacity(0.22), lineWidth: 0.5)
        }
    }
}
