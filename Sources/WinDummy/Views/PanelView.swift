import SwiftUI

/// The whole floating panel: header, quick actions, then the tabs.
struct PanelView: View {
    @EnvironmentObject private var model: PanelModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            HeaderView()
            ActionRow()

            TabSwitcher()
                .padding(.horizontal, Theme.sidePadding)
                .padding(.top, 12)
                .padding(.bottom, 10)

            Group {
                switch model.tab {
                case .clipboard:
                    ClipboardView()
                case .characters:
                    CharactersView()
                case .cheatSheet:
                    CheatSheetView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !model.unavailableHotKeys.isEmpty {
                HotKeyWarning(keys: model.unavailableHotKeys)
            }
            FooterView()
        }
        // Opening: the content settles into place once. The window fades in on its own.
        .keyframeAnimator(initialValue: OpenPose(), trigger: model.openCount) { content, pose in
            content
                .scaleEffect(pose.scale, anchor: .top)
                .offset(y: pose.offset)
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                if reduceMotion {
                    MoveKeyframe(1)
                } else {
                    MoveKeyframe(0.98)
                    CubicKeyframe(1, duration: 0.16)
                }
            }
            KeyframeTrack(\.offset) {
                if reduceMotion {
                    MoveKeyframe(0)
                } else {
                    MoveKeyframe(-4)
                    CubicKeyframe(0, duration: 0.16)
                }
            }
        }
        .font(Theme.mono(12))
        .foregroundStyle(Theme.text)
        .frame(width: Theme.panelSize.width, height: Theme.panelSize.height)
        .background(PanelGlass())
        .environment(\.colorScheme, .dark)
        .ignoresSafeArea()
        .onExitCommand {
            model.onClose()
        }
    }
}

private struct OpenPose {
    var scale: CGFloat = 1
    var offset: CGFloat = 0
}

// MARK: - Header

private struct HeaderView: View {
    @EnvironmentObject private var model: PanelModel

    var body: some View {
        HStack(spacing: 12) {
            AppBadge()

            VStack(alignment: .leading, spacing: 2) {
                Text("WinDummy")
                    .font(Theme.display(17, .bold))
                    .tracking(3.6)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.ink)
                    .shadow(color: Theme.shade.opacity(0.6), radius: 0, x: 0, y: 1)
                    .shadow(color: Theme.cyan.opacity(0.35), radius: 9)
                Text("For lost Windows people on Mac")
                    .font(Theme.mono(9.5))
                    .tracking(1.2)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.text3)
                    .lineLimit(1)
            }

            Spacer()

            Menu {
                Toggle(
                    "Launch at login",
                    isOn: Binding(
                        get: { model.launchAtLogin },
                        set: { model.setLaunchAtLogin($0) }
                    )
                )
                if !model.canDirectPaste {
                    Button("Enable direct paste…") {
                        model.onEnableDirectPaste()
                    }
                }
                Picker("Forget clips after", selection: $model.forgetAfterMinutes) {
                    Text("Never (until quit)").tag(0)
                    Text("15 minutes").tag(15)
                    Text("1 hour").tag(60)
                    Text("8 hours").tag(480)
                }
                Button("Clear clipboard history") {
                    model.onClearHistory()
                }
                Divider()
                Button("Quit WinDummy") {
                    model.onQuit()
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(Theme.symbol(13, .semibold))
                    .foregroundStyle(Theme.text)
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .frame(width: 32, height: 32)
            .background(RoundKeycap())
            .help("Options")
        }
        .padding(.horizontal, Theme.sidePadding)
        // The top 28 points are the (invisible) title bar, which swallows clicks.
        // The padding keeps the ⋯ button clear of it.
        .padding(.top, 22)
        .padding(.bottom, 14)
    }
}

/// Brainwave's round icon button, drawn behind the options menu.
private struct RoundKeycap: View {
    var body: some View {
        Circle()
            .fill(
                LinearGradient(colors: [Theme.glow(0.16), Theme.deep(0.06)], startPoint: .top, endPoint: .bottom)
                    .shadow(.inner(color: Color.white.opacity(0.22), radius: 0, x: 0, y: 1))
            )
            .overlay(Circle().strokeBorder(Theme.keyEdge, lineWidth: 1))
            .shadow(color: Theme.shade.opacity(0.45), radius: 0, x: 0, y: 2)
            .shadow(color: Theme.shade.opacity(0.3), radius: 5, x: 0, y: 5)
            .allowsHitTesting(false)
    }
}

// MARK: - Quick actions

/// The three screen capture actions as icon keycaps. What each one does is
/// shown beside them while the pointer is over it, in a line of fixed height.
private struct ActionRow: View {
    @EnvironmentObject private var model: PanelModel
    @EnvironmentObject private var hover: HoverTracker

    private var actions: [QuickAction] {
        [
            QuickAction(id: "snip", symbol: "scissors", title: "Snip area", keys: "⌃⌥⌘S", windowsKeys: "Win+Shift+S", run: model.onSnipArea),
            QuickAction(id: "window", symbol: "macwindow", title: "Copy window", keys: "⌃⌥⌘W", windowsKeys: "Alt+PrtScn", run: model.onSnipWindow),
            QuickAction(id: "record", symbol: "record.circle", title: "Record & more", keys: "⇧⌘5", windowsKeys: "Win+Shift+R", run: model.onOpenScreenshotToolbar),
        ]
    }

    private var hovered: QuickAction? {
        actions.first { hover.hoveredID == $0.hoverID }
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(actions) { action in
                IconKey(action: action)
            }
            ActionHint(action: hovered)
                .padding(.leading, 6)
        }
        .padding(.horizontal, Theme.sidePadding)
        .animation(Theme.hoverAnimation, value: hovered == nil)
    }
}

private struct QuickAction: Identifiable {
    let id: String
    let symbol: String
    let title: String
    let keys: String
    let windowsKeys: String
    let run: () -> Void

    var hoverID: String { "action-" + id }
}

/// What the hovered action does; a quiet label when none is.
private struct ActionHint: View {
    let action: QuickAction?

    var body: some View {
        // Two layers that stay in place; only their opacity changes, so fast
        // pointer moves never pile up insert and remove transitions.
        ZStack(alignment: .leading) {
            Text("Screen capture")
                .font(Theme.display(10.5, .semibold))
                .tracking(1.6)
                .textCase(.uppercase)
                .foregroundStyle(Theme.text3)
                .opacity(action == nil ? 1 : 0)

            HStack(spacing: 8) {
                if let action {
                    Text(action.title)
                        .font(Theme.display(13, .semibold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    KeyCap(action.keys, compact: true)
                    Text(action.windowsKeys)
                        .font(Theme.mono(10.5))
                        .foregroundStyle(Theme.text3)
                        .lineLimit(1)
                }
            }
            .opacity(action == nil ? 0 : 1)
        }
        .frame(maxWidth: .infinity, minHeight: 36, maxHeight: 36, alignment: .leading)
        .accessibilityHidden(true)
    }
}

/// A capture action as a keycap with only its icon on it.
private struct IconKey: View {
    let action: QuickAction

    @EnvironmentObject private var hover: HoverTracker

    private var isHovered: Bool { hover.hoveredID == action.hoverID }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        Button(action: action.run) {
            Image(systemName: action.symbol)
                .font(Theme.symbol(15, .semibold))
                .foregroundStyle(Theme.cyan)
                .shadow(color: Theme.cyan.opacity(0.4), radius: 4)
                .frame(width: 42, height: 36)
                .background(
                    shape
                        .fill(
                            LinearGradient(
                                colors: [Theme.glow(isHovered ? 0.26 : 0.16), Theme.deep(isHovered ? 0.1 : 0.06)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .shadow(.inner(color: Color.white.opacity(0.22), radius: 0, x: 0, y: 1))
                        )
                        .shadow(color: Theme.shade.opacity(0.45), radius: 0, x: 0, y: 2)
                        .shadow(color: Theme.shade.opacity(0.3), radius: 5, x: 0, y: 5)
                )
                .overlay(shape.strokeBorder(isHovered ? Theme.focusEdge : Theme.keyEdge, lineWidth: 1))
                .contentShape(shape)
        }
        .buttonStyle(PressStyle())
        .onPointerHover { isHovering in
            hover.update(action.hoverID, isHovering: isHovering)
        }
        .animation(Theme.hoverAnimation, value: isHovered)
        .help("\(action.title), \(action.keys). On Windows: \(action.windowsKeys)")
        .accessibilityLabel("\(action.title), \(action.keys)")
    }
}

// MARK: - Tabs

/// The tabs sit in a sunken track; the one that is on is a raised capsule.
private struct TabSwitcher: View {
    @EnvironmentObject private var model: PanelModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var capsule

    var body: some View {
        HStack(spacing: 4) {
            ForEach(PanelModel.Tab.allCases) { tab in
                let isOn = model.tab == tab
                Button {
                    if reduceMotion {
                        model.tab = tab
                    } else {
                        withAnimation(Theme.tabAnimation) {
                            model.tab = tab
                        }
                    }
                } label: {
                    Text(tab.title)
                        .font(Theme.mono(12, isOn ? .semibold : .regular))
                        .foregroundStyle(isOn ? Theme.ink : Theme.text3)
                        .frame(maxWidth: .infinity)
                        .frame(height: 26)
                        .background {
                            if isOn {
                                Capsule(style: .continuous)
                                    .fill(
                                        LinearGradient(colors: [Theme.glow(0.24), Theme.cyan.opacity(0.08)], startPoint: .top, endPoint: .bottom)
                                            .shadow(.inner(color: Color.white.opacity(0.25), radius: 0, x: 0, y: 1))
                                    )
                                    .overlay(Capsule(style: .continuous).strokeBorder(Theme.selectedEdge, lineWidth: 1))
                                    .shadow(color: Theme.shade.opacity(0.4), radius: 4, x: 0, y: 3)
                                    .matchedGeometryEffect(id: "on", in: capsule)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(3)
        .background(
            Capsule(style: .continuous)
                .fill(
                    Theme.well(0.4)
                        .shadow(.inner(color: Theme.shade.opacity(0.55), radius: 1.5, x: 0, y: 1))
                )
                .shadow(color: Color.white.opacity(0.08), radius: 0, x: 0, y: 1)
        )
    }
}

// MARK: - Hotkey warning

private struct HotKeyWarning: View {
    let keys: [String]

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(Theme.symbol(11))
                .foregroundStyle(Theme.amber)
            Text("\(keys.joined(separator: ", ")) \(keys.count == 1 ? "is" : "are") already used by another app, so \(keys.count == 1 ? "it does" : "they do") nothing here. The buttons above still work.")
                .font(Theme.mono(11))
                .foregroundStyle(Theme.warningText)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .sunkenSlot(edge: Theme.amberEdge, opacity: 0)
        .background(
            RoundedRectangle(cornerRadius: Theme.slotRadius, style: .continuous)
                .fill(Theme.warningFill)
        )
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
}

// MARK: - Footer

private struct FooterView: View {
    @EnvironmentObject private var model: PanelModel

    var body: some View {
        HStack(spacing: 8) {
            KeyCap("⌃⌥⌘V", compact: true)
            Text("opens this anywhere")

            Spacer()

            if model.canDirectPaste {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Theme.cyan)
                        .frame(width: 6, height: 6)
                        .shadow(color: Theme.cyan, radius: 3)
                    Text("Direct paste on")
                }
                .accessibilityElement(children: .combine)
            } else {
                Button("Enable direct paste") {
                    model.onEnableDirectPaste()
                }
                .buttonStyle(PillButtonStyle())
                .help("Lets a picked clip paste straight away, like Win+V. Needs the Accessibility permission.")
            }
        }
        .font(Theme.mono(11))
        .foregroundStyle(Theme.text3)
        .padding(.horizontal, Theme.sidePadding)
        .padding(.vertical, 10)
        .background(Theme.well(0.3))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Theme.footerLine)
                .frame(height: 1)
        }
    }
}
