import Foundation
import Testing
@testable import Kaskas

struct LanguageSettingsTests {
    @Test
    func appLanguagePropertiesAndLocales() {
        #expect(AppLanguage.system.rawValue == "system")
        #expect(!AppLanguage.system.displayName.isEmpty)

        #expect(AppLanguage.english.rawValue == "en")
        #expect(AppLanguage.english.displayName == "English")
        #expect(AppLanguage.english.localeIdentifier == "en")
        #expect(AppLanguage.english.locale.identifier == "en")

        #expect(AppLanguage.turkish.rawValue == "tr")
        #expect(AppLanguage.turkish.displayName == "Türkçe")
        #expect(AppLanguage.turkish.localeIdentifier == "tr")
        #expect(AppLanguage.turkish.locale.identifier == "tr")

        #expect(AppLanguage.japanese.rawValue == "ja")
        #expect(AppLanguage.japanese.displayName == "日本語")
        #expect(AppLanguage.japanese.localeIdentifier == "ja")
        #expect(AppLanguage.japanese.locale.identifier == "ja")

        #expect(AppLanguage.simplifiedChinese.rawValue == "zh-Hans")
        #expect(AppLanguage.simplifiedChinese.displayName == "简体中文")
        #expect(AppLanguage.simplifiedChinese.localeIdentifier == "zh-Hans")
        #expect(AppLanguage.simplifiedChinese.locale.identifier == "zh-Hans")
    }

    @Test
    @MainActor
    func updatingLanguageUpdatesControllerLocaleAndDefaults() {
        let suiteName = "LanguageSettingsTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = SessionStore(defaults: defaults)
        let controller = SessionController(store: store)

        var config = controller.configuration
        config.appLanguage = .english
        controller.updateConfiguration(config)

        #expect(controller.configuration.appLanguage == .english)
        #expect(controller.locale.identifier == "en")

        config.appLanguage = .turkish
        controller.updateConfiguration(config)

        #expect(controller.configuration.appLanguage == .turkish)
        #expect(controller.locale.identifier == "tr")

        config.appLanguage = .japanese
        controller.updateConfiguration(config)

        #expect(controller.configuration.appLanguage == .japanese)
        #expect(controller.locale.identifier == "ja")

        config.appLanguage = .simplifiedChinese
        controller.updateConfiguration(config)

        #expect(controller.configuration.appLanguage == .simplifiedChinese)
        #expect(controller.locale.identifier == "zh-Hans")

        config.appLanguage = .system
        controller.updateConfiguration(config)

        #expect(controller.configuration.appLanguage == .system)
    }

    @Test
    @MainActor
    func screenLockPausesFocusSessionAndResumeExtendsDeadline() {
        let suiteName = "LockTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let start = Date()
        let store = SessionStore(defaults: defaults)
        let controller = SessionController(store: store, now: start)
        controller.start()

        let initialEndsAt = controller.sessionSnapshot.endsAt
        let lockTime = start.addingTimeInterval(10 * 60)
        controller.screenOrSessionDidLock(at: lockTime)

        let unlockTime = lockTime.addingTimeInterval(30 * 60)
        controller.screenOrSessionDidUnlock(at: unlockTime)

        #expect(controller.sessionSnapshot.endsAt > initialEndsAt)
        #expect(controller.sessionSnapshot.phase == .focusing)
    }

    @Test
    @MainActor
    func categoryApplicationCountUsesSelectedLanguageAndPluralForms() {
        let english = Locale(identifier: "en")
        let turkish = Locale(identifier: "tr")
        #expect(CategorySettingsView.applicationCountLabel(0, locale: english) == "0 apps")
        #expect(CategorySettingsView.applicationCountLabel(1, locale: english) == "1 app")
        #expect(CategorySettingsView.applicationCountLabel(26, locale: english) == "26 apps")
        #expect(CategorySettingsView.applicationCountLabel(1, locale: turkish) == "1 uygulama")
        #expect(CategorySettingsView.applicationCountLabel(26, locale: turkish) == "26 uygulama")
    }

    @Test
    func dynamicLocalizationHelpersResolveCorrectLanguages() {
        let trLocale = Locale(identifier: "tr")
        let enLocale = Locale(identifier: "en")

        // 1. Categories
        #expect(AppCategory.coding.localizedName(for: trLocale) == "Yazılım")
        #expect(AppCategory.coding.localizedName(for: enLocale) == "Coding")
        #expect(AppCategory.browsing.localizedName(for: trLocale) == "İnternet")
        #expect(AppCategory.browsing.localizedName(for: enLocale) == "Browsing")
        #expect(AppCategory.productivity.localizedName(for: trLocale) == "Üretkenlik")
        #expect(AppCategory.productivity.localizedName(for: enLocale) == "Productivity")

        // 2. Break layout names
        #expect(localizedString("settings.breakLayout.horizon", locale: trLocale) == "Ufuk")
        #expect(localizedString("settings.breakLayout.horizon", locale: enLocale) == "Horizon")
        #expect(localizedString("settings.breakLayout.horizon", locale: Locale(identifier: "ja")) == "ホライズン")
        #expect(localizedString("settings.breakLayout.horizon", locale: Locale(identifier: "zh-Hans")) == "地平线")
        #expect(localizedString("settings.breakLayout.gentleBar", locale: trLocale) == "Zarif Çubuk")
        #expect(localizedString("settings.breakLayout.gentleBar", locale: enLocale) == "Gentle Bar")
        #expect(localizedString("settings.breakLayout.minimal", locale: trLocale) == "Sade")
        #expect(localizedString("settings.breakLayout.minimal", locale: enLocale) == "Minimal")
        #expect(localizedString("settings.breakLayout.minimal", locale: Locale(identifier: "ja")) == "シンプル")
        #expect(localizedString("settings.breakLayout.minimal", locale: Locale(identifier: "zh-Hans")) == "简约")

        // 3. Durations
        let trMinutes = SessionDuration.minutesLabel(47 * 60, locale: trLocale)
        let enMinutes = SessionDuration.minutesLabel(47 * 60, locale: enLocale)
        #expect(trMinutes.contains("47") && trMinutes.contains("dk") && !trMinutes.contains("dk."))
        #expect(enMinutes.contains("47") && enMinutes.contains("min"))

        let trHours = StatisticsDuration.label(2 * 3600, locale: trLocale)
        let enHours = StatisticsDuration.label(2 * 3600, locale: enLocale)
        #expect(trHours.contains("2,0") && trHours.contains("sa") && !trHours.contains("sa."))
        #expect(enHours.contains("2.0") && enHours.contains("hr"))
    }
}
