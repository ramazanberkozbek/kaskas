import Foundation

enum MenuBarDurationFormatter {
    static func string(for remaining: TimeInterval, locale: Locale = .current, showUnit: Bool = true) -> String {
        let minutes = max(1, Int(ceil(remaining / 60)))
        guard showUnit else { return "\(minutes)" }
        let isTurkish = locale.language.languageCode?.identifier == "tr" || locale.identifier.hasPrefix("tr")
        let unit = isTurkish ? "d" : "m"
        return "\(minutes)\(unit)"
    }

    static func screenTimeString(for seconds: TimeInterval, locale: Locale = .current) -> String {
        let totalMinutes = max(0, Int(seconds / 60))
        let hours = totalMinutes / 60
        let extraMinutes = totalMinutes % 60
        let isTurkish = locale.language.languageCode?.identifier == "tr" || locale.identifier.hasPrefix("tr")
        let format = Measurement<UnitDuration>.FormatStyle(
            width: .abbreviated,
            usage: .asProvided
        ).locale(locale)

        func minuteLabel(_ value: Int) -> String {
            let label = Measurement(value: Double(value), unit: UnitDuration.minutes).formatted(format)
            return isTurkish ? label.replacingOccurrences(of: "dk.", with: "dk") : label
        }

        func hourLabel(_ value: Int) -> String {
            let label = Measurement(value: Double(value), unit: UnitDuration.hours).formatted(format)
            return isTurkish ? label.replacingOccurrences(of: "sa.", with: "sa") : label
        }

        if hours == 0 {
            return minuteLabel(extraMinutes)
        }
        guard extraMinutes > 0 else { return hourLabel(hours) }
        return "\(hourLabel(hours)) \(minuteLabel(extraMinutes))"
    }

    static func activeHoursResumeString(
        for next: Date,
        relativeTo now: Date = .now,
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> String {
        var cal = calendar
        cal.locale = locale
        let startOfNow = cal.startOfDay(for: now)
        let startOfNext = cal.startOfDay(for: next)
        let dayDiff = cal.dateComponents([.day], from: startOfNow, to: startOfNext).day ?? 0

        let isTurkish = locale.language.languageCode?.identifier == "tr" || locale.identifier.hasPrefix("tr")

        let dayLabel: String
        if dayDiff == 0 {
            dayLabel = isTurkish ? "Bugün" : "today"
        } else if dayDiff == 1 {
            dayLabel = isTurkish ? "Yarın" : "tomorrow"
        } else {
            dayLabel = next.formatted(.dateTime.weekday(.wide).locale(locale))
        }

        let timeLabel = next.formatted(.dateTime.hour().minute().locale(locale))

        if isTurkish {
            return "Devam: \(dayLabel) \(timeLabel)"
        } else {
            return "Resumes \(dayLabel) at \(timeLabel)"
        }
    }
}
