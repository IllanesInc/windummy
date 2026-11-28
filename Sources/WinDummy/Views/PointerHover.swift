import AppKit
import SwiftUI

extension View {
    /// Like `onHover`, but it also works while WinDummy is not the active app.
    ///
    /// The panel takes keyboard focus without activating the app (that is what
    /// lets a picked clip paste into the app you were in). SwiftUI's `onHover`
    /// only reports the pointer some of the time in that state, so the hover
    /// highlights and the hint beside the capture buttons could stay dark. An
    /// AppKit tracking area with `.activeAlways` reports it every time.
    func onPointerHover(_ action: @escaping (Bool) -> Void) -> some View {
        overlay(PointerHoverArea(onChange: action))
    }
}

private struct PointerHoverArea: NSViewRepresentable {
    let onChange: (Bool) -> Void

    func makeNSView(context: Context) -> PointerHoverView {
        let view = PointerHoverView()
        view.onChange = onChange
        return view
    }

    func updateNSView(_ view: PointerHoverView, context: Context) {
        view.onChange = onChange
    }

    static func dismantleNSView(_ view: PointerHoverView, coordinator: ()) {
        view.leave()
    }
}

final class PointerHoverView: NSView {
    var onChange: ((Bool) -> Void)?
    private var isInside = false

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: .zero,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self
        ))
    }

    override func mouseEntered(with event: NSEvent) {
        isInside = true
        onChange?(true)
    }

    override func mouseExited(with event: NSEvent) {
        leave()
    }

    /// Clicks, scrolling and tooltips go to the SwiftUI view underneath.
    override func hitTest(_ point: NSPoint) -> NSView? {
        nil
    }

    func leave() {
        guard isInside else { return }
        isInside = false
        onChange?(false)
    }
}
