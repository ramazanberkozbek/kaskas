import AppKit
import Carbon.HIToolbox
import SwiftUI

nonisolated struct NotchShape: Shape {
    private var topCornerRadius: CGFloat
    private var bottomCornerRadius: CGFloat

    init(
        topCornerRadius: CGFloat = 6,
        bottomCornerRadius: CGFloat = 14
    ) {
        self.topCornerRadius = topCornerRadius
        self.bottomCornerRadius = bottomCornerRadius
    }

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get {
            AnimatablePair(topCornerRadius, bottomCornerRadius)
        }
        set {
            topCornerRadius = newValue.first
            bottomCornerRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))

        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topCornerRadius, y: rect.minY + topCornerRadius),
            control: CGPoint(x: rect.minX + topCornerRadius, y: rect.minY)
        )

        path.addLine(
            to: CGPoint(x: rect.minX + topCornerRadius, y: rect.maxY - bottomCornerRadius)
        )

        path.addQuadCurve(
            to: CGPoint(x: rect.minX + topCornerRadius + bottomCornerRadius, y: rect.maxY),
            control: CGPoint(x: rect.minX + topCornerRadius, y: rect.maxY)
        )

        path.addLine(
            to: CGPoint(x: rect.maxX - topCornerRadius - bottomCornerRadius, y: rect.maxY)
        )

        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - topCornerRadius, y: rect.maxY - bottomCornerRadius),
            control: CGPoint(x: rect.maxX - topCornerRadius, y: rect.maxY)
        )

        path.addLine(
            to: CGPoint(x: rect.maxX - topCornerRadius, y: rect.minY + topCornerRadius)
        )

        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.minY),
            control: CGPoint(x: rect.maxX - topCornerRadius, y: rect.minY)
        )

        path.closeSubpath()

        return path
    }
}

nonisolated struct BreakWarningNotchMetrics: Equatable, Sendable {
    static let openedTopCornerRadius: CGFloat = 18
    static let openedBottomCornerRadius: CGFloat = 26
    static let closedTopCornerRadius: CGFloat = 6
    static let closedBottomCornerRadius: CGFloat = 12
    static let horizontalContentPadding: CGFloat = 28
    static let shadowHorizontalPadding: CGFloat = 24
    static let shadowBottomPadding: CGFloat = 28

    let hasHardwareNotch: Bool
    let closedWidth: CGFloat
    let closedHeight: CGFloat

    init(hasHardwareNotch: Bool, closedWidth: CGFloat, closedHeight: CGFloat) {
        self.hasHardwareNotch = hasHardwareNotch
        self.closedWidth = closedWidth
        self.closedHeight = closedHeight
    }

    @MainActor
    init(screen: NSScreen?) {
        let hasNotch = (screen?.safeAreaInsets.top ?? 0) > 0
        let width: CGFloat
        if let screen,
           let leftWidth = screen.auxiliaryTopLeftArea?.width,
           let rightWidth = screen.auxiliaryTopRightArea?.width {
            width = max(120, screen.frame.width - leftWidth - rightWidth + 4)
        } else {
            width = 185
        }
        let height = hasNotch ? (screen?.safeAreaInsets.top ?? 34) : 0
        self.init(hasHardwareNotch: hasNotch, closedWidth: width, closedHeight: height)
    }

    var openedBodyWidth: CGFloat {
        max(528, closedWidth + 320)
    }

    var contentWidth: CGFloat {
        openedBodyWidth - Self.horizontalContentPadding * 2
    }

    var wingWidth: CGFloat {
        max(96, (contentWidth - closedWidth) / 2)
    }

    var topRowHeight: CGFloat {
        hasHardwareNotch ? max(38, closedHeight) : 38
    }

    var topContentInset: CGFloat {
        hasHardwareNotch ? 4 : 14
    }

    var openedShapeWidth: CGFloat {
        openedBodyWidth + Self.openedTopCornerRadius * 2
    }

    var openedShapeHeight: CGFloat {
        topContentInset + topRowHeight + 116
    }

    var collapsedShapeWidth: CGFloat {
        hasHardwareNotch ? (closedWidth + Self.closedTopCornerRadius * 2) : closedWidth
    }

    var collapsedShapeHeight: CGFloat {
        hasHardwareNotch ? max(24, closedHeight) : 4
    }

    var panelSize: CGSize {
        CGSize(
            width: openedShapeWidth + Self.shadowHorizontalPadding * 2,
            height: openedShapeHeight + Self.shadowBottomPadding
        )
    }

    static func panelFrame(on screenFrame: CGRect, metrics: BreakWarningNotchMetrics) -> NSRect {
        let size = metrics.panelSize
        return NSRect(
            x: round(screenFrame.midX - size.width / 2),
            y: screenFrame.maxY - size.height,
            width: size.width,
            height: size.height
        )
    }
}

@MainActor
final class BreakWarningNotchState: ObservableObject {
    enum Phase: Equatable {
        case collapsed
        case expanded
        case collapsing
    }

    @Published var phase: Phase = .collapsed

    var isExpanded: Bool {
        phase == .expanded
    }
}

enum BreakWarningNotchTiming {
    static let dismissDuration: TimeInterval = 0.30
}

@MainActor
final class BreakWarningHotKey {
    nonisolated private static let signature: OSType = 0x4B534B57 // 'KSKW'
    nonisolated private static let hotKeyIdentifier: UInt32 = 1

    nonisolated(unsafe) private var hotKeyRef: EventHotKeyRef?
    nonisolated(unsafe) private var eventHandlerRef: EventHandlerRef?
    private var onTrigger: (() -> Void)?

    deinit {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
        }
        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
        }
    }

    func register(onTrigger: @escaping () -> Void) {
        self.onTrigger = onTrigger
        guard hotKeyRef == nil else { return }

        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        let userData = Unmanaged.passUnretained(self).toOpaque()
        let handlerStatus = InstallEventHandler(
            GetApplicationEventTarget(),
            { _, event, userData in
                guard let event, let userData else { return noErr }
                var pressedID = EventHotKeyID()
                let paramStatus = GetEventParameter(
                    event,
                    EventParamName(kEventParamDirectObject),
                    EventParamType(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &pressedID
                )
                guard paramStatus == noErr,
                      pressedID.signature == BreakWarningHotKey.signature,
                      pressedID.id == BreakWarningHotKey.hotKeyIdentifier else {
                    return OSStatus(eventNotHandledErr)
                }
                let holder = Unmanaged<BreakWarningHotKey>.fromOpaque(userData).takeUnretainedValue()
                DispatchQueue.main.async {
                    holder.handleTriggered()
                }
                return noErr
            },
            1,
            &eventType,
            userData,
            &eventHandlerRef
        )
        guard handlerStatus == noErr else { return }

        let hotKeyID = EventHotKeyID(signature: Self.signature, id: Self.hotKeyIdentifier)
        let registerStatus = RegisterEventHotKey(
            UInt32(kVK_Escape),
            UInt32(optionKey),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        if registerStatus != noErr {
            unregister()
        }
    }

    func unregister() {
        onTrigger = nil
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        if let eventHandlerRef {
            RemoveEventHandler(eventHandlerRef)
            self.eventHandlerRef = nil
        }
    }

    private func handleTriggered() {
        onTrigger?()
    }
}
