import AppKit
import SwiftUI

/// A keyboard key, or a key combination, drawn as a keycap: a face lit from
/// above, a light top edge and a dark line under it.
struct KeyCap: View {
    enum Tint {
        case plain
        /// The ⌘-number of a pinned clip.
        case amber
    }

    private let text: String
    private let compact: Bool
    private let tint: Tint

    init(_ text: String, compact: Bool = false, tint: Tint = .plain) {
        self.text = text
        self.compact = compact
        self.tint = tint
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: compact ? Theme.compactKeyRadius : Theme.keyRadius, style: .continuous)
        Text(text)
            .font(Theme.mono(compact ? 10.5 : 11, .semibold))
            .foregroundStyle(tint == .amber ? Theme.amberHi : Theme.ink)
            .padding(.horizontal, compact ? 5 : 7)
            .padding(.vertical, compact ? 1.5 : 2.5)
            .background(
                shape
                    .fill(
                        LinearGradient(colors: faceColors, startPoint: .top, endPoint: .bottom)
                            .shadow(.inner(color: Color.white.opacity(0.22), radius: 0, x: 0, y: 1))
                    )
                    .shadow(color: Theme.shade.opacity(0.5), radius: 0, x: 0, y: compact ? 1.5 : 2)
            )
            .overlay(shape.strokeBorder(tint == .amber ? Theme.amberKeyEdge : Theme.keyEdge, lineWidth: 1))
            .fixedSize()
    }

    private var faceColors: [Color] {
        switch tint {
        case .plain: return [Theme.glow(0.22), Theme.deep(0.08)]
        case .amber: return [Theme.amberGlow(0.22), Theme.amberGlow(0.06)]
        }
    }
}

/// The app's mark: a small glass dome with a ⌘ where Brainwave has its radar.
struct AppBadge: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: Theme.glow(0.5), location: 0),
                            .init(color: Theme.deep(0.75), location: 0.46),
                            .init(color: Theme.well(0.95), location: 1),
                        ],
                        center: UnitPoint(x: 0.34, y: 0.26),
                        startRadius: 0,
                        endRadius: 26
                    )
                    .shadow(.inner(color: Theme.shade.opacity(0.5), radius: 5, x: 0, y: -6))
                )
            Circle()
                .strokeBorder(Theme.selectedEdge, lineWidth: 1)
            Image(systemName: "command")
                .font(Theme.symbol(15, .bold))
                .foregroundStyle(Theme.ink)
                .shadow(color: Theme.cyan.opacity(0.8), radius: 3)
            // The glint, top left.
            Ellipse()
                .fill(Color.white.opacity(0.26))
                .frame(width: 16, height: 8)
                .rotationEffect(.degrees(-24))
                .offset(x: -5, y: -10)
        }
        .frame(width: 36, height: 36)
        .clipShape(Circle())
        .shadow(color: Theme.shade.opacity(0.5), radius: 4, x: 0, y: 3)
        .shadow(color: Theme.cyan.opacity(0.25), radius: 7)
        .accessibilityHidden(true)
    }
}

struct SearchField: View {
    @Binding var text: String
    let prompt: String
    var focused: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(Theme.symbol(12))
                .foregroundStyle(Theme.text3)

            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Theme.text3))
                .textFieldStyle(.plain)
                .foregroundStyle(Theme.ink)
                .focused(focused)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(Theme.symbol(12))
                        .foregroundStyle(Theme.text3)
                }
                .buttonStyle(.plain)
                .help("Clear search")
            }
        }
        .font(Theme.mono(12))
        .tint(Theme.cyan)
        .padding(.horizontal, 12)
        .frame(height: 36)
        .sunkenSlot(edge: focused.wrappedValue ? Theme.focusEdge : Theme.hairline, opacity: 0.5)
        .padding(.horizontal, Theme.sidePadding)
    }
}

struct EmptyState: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .font(Theme.symbol(28, .light))
                .foregroundStyle(Theme.text3)
            Text(title)
                .font(Theme.display(13, .semibold))
                .foregroundStyle(Theme.text)
            Text(message)
                .font(Theme.mono(11))
                .foregroundStyle(Theme.text3)
                .lineSpacing(3)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// The small uppercase heading above a group: "PINNED", "FAVORITES", "FINDER".
struct SectionLabel: View {
    let title: String
    let symbol: String
    var symbolColor: Color = Theme.text3

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(Theme.symbol(9.5, .semibold))
                .foregroundStyle(symbolColor)
            Text(title)
                .font(Theme.display(10.5, .semibold))
                .tracking(1.6)
                .textCase(.uppercase)
                .foregroundStyle(Theme.text3)
        }
        .accessibilityElement(children: .combine)
    }
}
