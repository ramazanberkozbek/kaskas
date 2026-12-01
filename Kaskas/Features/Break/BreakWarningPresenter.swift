import AppKit
import SwiftUI

@MainActor
final class BreakWarningPresenter {
    private(set) var panel: NSPanel?
    private var notchState: BreakWarningNotchState?
    private var presentedMetrics: BreakWarningNotchMetrics?
    private var presentedEndDate: Date?
    private var presentedPausedRemaining: TimeInterval?
    private var presentedTypingIndicator = true
    private var dismissedEndDate: Date?
    private var isShowingPreview = false
    private var dismissalTask: Task<Void, Never>?
    private var closingPanels: [NSPanel] = []
    private var closingTasks: [Task<Void, Never>] = []
    private let escapeHotKey = BreakWarningHotKey()
    private let cursorCountdown = CursorBreakCountdownPresenter.shared

    func show(
        endsAt: Date,
        leadTime: TimeInterval,
        position: NotificationPosition = .center,
        isPreview: Bool = false,
        pausedRemaining: TimeInterval? = nil,
        typingIndicatorEnabled: Bool = true,
        onStart: @escaping () -> Void,
        onPostpone: @escaping (TimeInterval) -> Void,
        onSkip: @escaping () -> Void
    ) {
        if !isPreview, dismissedEndDate == endsAt { return }
        if panel?.isVisible == true, presentedEndDate == endsAt,
           presentedPausedRemaining == pausedRemaining,
           presentedTypingIndicator == typingIndicatorEnabled, !isPreview { return }
        dismissalTask?.cancel()
        dismissalTask = nil

        if let panel, panel.isVisible, isShowingPreview == isPreview,
           let notchState,
           let metrics = presentedMetrics,
           let hostingView = panel.contentView as? NonactivatingHostingView<BreakWarningView> {
            let content = BreakWarningView(
                endsAt: endsAt,
                leadTime: leadTime,
                pausedRemaining: pausedRemaining,
                locale: AppLanguage.currentLocale,
                metrics: metrics,
                notchState: notchState,
                onStart: onStart,
                onPostpone: onPostpone,
                onSkip: onSkip
            )
            // Keep the window, position and stacking order intact.
            // Only the countdown data changes when typing begins or ends.
            var transaction = Transaction(animation: nil)
            transaction.disablesAnimations = true
            withTransaction(transaction) { hostingView.rootView = content }
        } else {
            dismissImmediately()
            let mouseLocation = NSEvent.mouseLocation
            guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouseLocation) })
                ?? NSScreen.main
                ?? NSScreen.screens.first else { return }

            let metrics = BreakWarningNotchMetrics(screen: screen)
            let frame = BreakWarningNotchMetrics.panelFrame(on: screen.frame, metrics: metrics)
            let state = BreakWarningNotchState()
            let content = BreakWarningView(
                endsAt: endsAt,
                leadTime: leadTime,
                pausedRemaining: pausedRemaining,
                locale: AppLanguage.currentLocale,
                metrics: metrics,
                notchState: state,
                onStart: onStart,
                onPostpone: onPostpone,
                onSkip: onSkip
            )

            let panel = BreakWarningPanel(
                contentRect: frame,
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            let contentView = NonactivatingHostingView(rootView: content)
            contentView.sizingOptions = []
            contentView.frame = NSRect(origin: .zero, size: frame.size)
            panel.contentView = contentView
            panel.isFloatingPanel = true
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = false
            panel.isMovable = false
            panel.titleVisibility = .hidden
            panel.titlebarAppearsTransparent = true
            panel.appearance = NSAppearance(named: .darkAqua)
            panel.animationBehavior = .none
            panel.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
            panel.hidesOnDeactivate = false
            panel.collectionBehavior = [
                .fullScreenAuxiliary,
                .stationary,
                .canJoinAllSpaces,
                .canJoinAllApplications,
                .ignoresCycle,
                .transient
            ]
            panel.isReleasedWhenClosed = false
            panel.setFrame(frame, display: true)
            panel.orderFrontRegardless()

            self.panel = panel
            self.notchState = state
            self.presentedMetrics = metrics

            CATransaction.flush()
            DispatchQueue.main.async {
                if state.phase == .collapsed {
                    state.phase = .expanded
                }
            }
        }

        presentedEndDate = endsAt
        presentedPausedRemaining = pausedRemaining
        presentedTypingIndicator = typingIndicatorEnabled
        isShowingPreview = isPreview
        escapeHotKey.register(onTrigger: onSkip)
        if pausedRemaining != nil {
            if typingIndicatorEnabled { cursorCountdown.showTypingPause() }
            else { cursorCountdown.dismiss() }
            return
        }
        cursorCountdown.show(endsAt: endsAt, leadTime: leadTime)

        dismissalTask = Task { @MainActor [weak self] in
            let displayTime = max(0, endsAt.timeIntervalSinceNow)
            do { try await Task.sleep(for: .seconds(displayTime)) } catch { return }
            guard !Task.isCancelled, let self, self.presentedEndDate == endsAt else { return }
            if !isPreview { self.dismissedEndDate = endsAt }
            self.dismiss()
        }
    }

    func dismiss() {
        dismissalTask?.cancel()
        dismissalTask = nil
        escapeHotKey.unregister()
        cursorCountdown.dismiss()

        let activePanel = panel
        let activeState = notchState

        panel = nil
        notchState = nil
        presentedMetrics = nil
        presentedEndDate = nil
        presentedPausedRemaining = nil
        isShowingPreview = false

        guard let activePanel else { return }
        activePanel.ignoresMouseEvents = true

        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion || activeState == nil {
            activePanel.orderOut(nil)
            return
        }

        activeState?.phase = .collapsing
        closingPanels.append(activePanel)
        let closeTask = Task { @MainActor [weak self, weak activePanel] in
            do {
                try await Task.sleep(for: .seconds(BreakWarningNotchTiming.dismissDuration))
            } catch {
                return
            }
            guard !Task.isCancelled, let activePanel else { return }
            activePanel.orderOut(nil)
            self?.closingPanels.removeAll { $0 === activePanel }
        }
        closingTasks.append(closeTask)
    }

    func dismissPreview() {
        if isShowingPreview { dismiss() }
    }

    func suppress(endsAt: Date) {
        dismissedEndDate = endsAt
    }

    private func dismissImmediately() {
        closingTasks.forEach { $0.cancel() }
        closingTasks.removeAll()
        closingPanels.forEach { $0.orderOut(nil) }
        closingPanels.removeAll()

        dismissalTask?.cancel()
        dismissalTask = nil
        escapeHotKey.unregister()
        cursorCountdown.dismiss()
        panel?.orderOut(nil)
        panel = nil
        notchState = nil
        presentedMetrics = nil
        presentedEndDate = nil
        presentedPausedRemaining = nil
        isShowingPreview = false
    }
}

private final class BreakWarningPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

private final class NonactivatingHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }
}
