import AppKit
import CoreText
import SwiftUI

/// Every colour, font, radius and shadow the panel uses, in one place.
///
/// The look follows Brainwave's "Deck med djup": dark glass, cyan for what you
/// can act on, amber for what you have kept, depth from light and shadow only.
/// View files take their values from here and hold no literal colours or fonts.
enum Theme {
    // MARK: Sizes

    static let panelSize = CGSize(width: 420, height: 600)
    /// The corner radius macOS gives a titled window. The glass edges follow it.
    static let windowRadius: CGFloat = 16
    static let sidePadding: CGFloat = 16

    /// Raised plates: tiles, character cards, the selected row.
    static let plateRadius: CGFloat = 16
    /// Sunken slots: the search field, grouped cards, banners.
    static let slotRadius: CGFloat = 14
    /// A row in a list.
    static let rowRadius: CGFloat = 14
    static let keyRadius: CGFloat = 7
    static let compactKeyRadius: CGFloat = 6

    // MARK: Palette

    static let cyan = Color(hex: 0x5FE3FF)
    static let cyanHi = Color(hex: 0x8CECFF)
    static let amber = Color(hex: 0xFFB454)
    static let amberHi = Color(hex: 0xFFC37A)
    /// Titles and the main text of a row.
    static let ink = Color(hex: 0xEAFAFF)
    static let text = Color(hex: 0xD8F1FB)
    /// Secondary text.
    static let text2 = Color(hex: 0xA9C7D6)
    /// The faintest text: hints, times, captions. On the glass only: raised
    /// plates are lighter, so faint text on them uses text2 (as Brainwave does).
    static let text3 = Color(hex: 0x8FB3C7)
    /// Errors only. Nothing in the panel uses it yet.
    static let down = Color(hex: 0xFF8A96)
    /// Text on the hotkey warning, a light amber that reads on its dark amber fill.
    static let warningText = Color(hex: 0xFFE2BD)
    /// Text drawn on a solid cyan face.
    static let onCyan = Color(hex: 0x04222C)

    /// The thin line between rows.
    static let hairline = Color(red: 95 / 255, green: 227 / 255, blue: 1, opacity: 0.14)
    /// The 1 pt edge round glass, plates and keycaps.
    static let edge = Color(red: 170 / 255, green: 238 / 255, blue: 1, opacity: 0.22)
    /// The cyan outline of something selected or focused.
    static let selectedEdge = Color(red: 95 / 255, green: 227 / 255, blue: 1, opacity: 0.5)
    /// Keycap and button outlines: strong enough for 3:1 against the glass and
    /// plates over a white desktop (measured, WD1). Plates and glass keep `edge`.
    static let keyEdge = Color(red: 170 / 255, green: 238 / 255, blue: 1, opacity: 0.6)
    static let amberKeyEdge = Color(red: 1, green: 180 / 255, blue: 84 / 255, opacity: 0.7)
    /// The outline of the focused search field.
    static let focusEdge = Color(red: 95 / 255, green: 227 / 255, blue: 1, opacity: 0.8)
    static let footerLine = Color(red: 95 / 255, green: 227 / 255, blue: 1, opacity: 0.16)

    /// The colour light from above takes: the top of every gradient face.
    static func glow(_ opacity: Double) -> Color {
        Color(red: 150 / 255, green: 232 / 255, blue: 1, opacity: opacity)
    }

    /// The bottom of a plate's gradient face.
    static func deep(_ opacity: Double) -> Color {
        Color(red: 60 / 255, green: 120 / 255, blue: 150 / 255, opacity: opacity)
    }

    /// The near-black navy of sunken slots.
    static func well(_ opacity: Double) -> Color {
        Color(red: 3 / 255, green: 10 / 255, blue: 16 / 255, opacity: opacity)
    }

    static let shade = Color.black

    // Glass
    /// Brainwave uses 0.55 over the OS blur. Here 0.72: over a white desktop the
    /// faintest text (text3) needs the darker base to keep 4.5:1 (measured, WD1).
    static let glassBase = Color(red: 6 / 255, green: 18 / 255, blue: 28 / 255, opacity: 0.72)
    static let glassGradient = LinearGradient(
        stops: [
            .init(color: glow(0.18), location: 0),
            .init(color: Color(red: 24 / 255, green: 58 / 255, blue: 82 / 255, opacity: 0.42), location: 0.3),
            .init(color: Color(red: 6 / 255, green: 18 / 255, blue: 28 / 255, opacity: 0.66), location: 1),
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    static let glassLightEdge = Color(red: 210 / 255, green: 248 / 255, blue: 1, opacity: 0.3)
    static let glassDarkEdge = Color.black.opacity(0.45)
    static let glassInnerGlow = Color(red: 95 / 255, green: 227 / 255, blue: 1, opacity: 0.06)

    // Amber surfaces: the pinned ⌘-keycap and the warning banner.
    static func amberGlow(_ opacity: Double) -> Color {
        Color(red: 1, green: 196 / 255, blue: 120 / 255, opacity: opacity)
    }

    static let amberEdge = Color(red: 1, green: 180 / 255, blue: 84 / 255, opacity: 0.55)
    static let warningFill = Color(red: 48 / 255, green: 28 / 255, blue: 6 / 255, opacity: 0.6)

    // MARK: Motion

    static let hoverAnimation = Animation.easeOut(duration: 0.12)
    static let selectAnimation = Animation.easeOut(duration: 0.14)
    static let tabAnimation = Animation.easeOut(duration: 0.18)
    static let arriveAnimation = Animation.easeOut(duration: 0.18)

    // MARK: Fonts

    enum DisplayWeight {
        case medium, semibold, bold
    }

    enum MonoWeight {
        case regular, medium, semibold
    }

    /// Chakra Petch: titles and labels.
    static func display(_ size: CGFloat, _ weight: DisplayWeight = .semibold) -> Font {
        switch weight {
        case .medium: return font("ChakraPetch-Medium", size, fallback: .medium)
        case .semibold: return font("ChakraPetch-SemiBold", size, fallback: .semibold)
        case .bold: return font("ChakraPetch-Bold", size, fallback: .bold)
        }
    }

    /// IBM Plex Mono: everything else.
    static func mono(_ size: CGFloat, _ weight: MonoWeight = .regular) -> Font {
        switch weight {
        case .regular: return font("IBMPlexMono", size, fallback: .regular)
        case .medium: return font("IBMPlexMono-Medm", size, fallback: .medium)
        case .semibold: return font("IBMPlexMono-SmBld", size, fallback: .semibold)
        }
    }

    /// SF Symbols keep the system font; only their size and weight come from here.
    static func symbol(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    private static var fontCache: [String: Font] = [:]

    /// A font from the bundled files, with the system font behind it for the
    /// characters they do not have (⌘ ⌥ ⌃ ⇧ ⌫ ⏎ ⋯): those then look as they do
    /// in macOS menus. Without the bundled files it is the system font.
    private static func font(_ postScriptName: String, _ size: CGFloat, fallback: NSFont.Weight) -> Font {
        let key = "\(postScriptName)-\(size)"
        if let cached = fontCache[key] {
            return cached
        }
        let system = NSFont.systemFont(ofSize: size, weight: fallback)
        let made: Font
        if FontRegistry.isRegistered {
            let descriptor = CTFontDescriptorCreateWithAttributes([
                kCTFontNameAttribute: postScriptName,
                kCTFontCascadeListAttribute: [system.fontDescriptor as CTFontDescriptor],
            ] as CFDictionary)
            made = Font(CTFontCreateWithFontDescriptor(descriptor, size, nil))
        } else {
            made = Font(system as CTFont)
        }
        fontCache[key] = made
        return made
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// MARK: - Fonts on disk

/// Registers the fonts in WinDummy.app/Contents/Resources/Fonts for this process.
enum FontRegistry {
    private(set) static var isRegistered = false

    static func register() {
        guard let folder = Bundle.main.resourceURL?.appendingPathComponent("Fonts"),
              let files = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        else {
            NSLog("WinDummy: no bundled fonts, using the system font")
            return
        }
        let fonts = files.filter { ["ttf", "otf"].contains($0.pathExtension.lowercased()) }
        guard !fonts.isEmpty else {
            NSLog("WinDummy: no bundled fonts, using the system font")
            return
        }
        var failed = 0
        for url in fonts {
            var error: Unmanaged<CFError>?
            if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
                failed += 1
                NSLog("WinDummy: could not register \(url.lastPathComponent): \(String(describing: error?.takeRetainedValue()))")
            }
        }
        isRegistered = failed == 0
    }
}

// MARK: - Surfaces

extension View {
    /// A raised plate: light from above, a dark line under it, a soft drop shadow.
    func raisedPlate(radius: CGFloat = Theme.plateRadius, lit: Bool = false, selected: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return background(
            shape
                .fill(
                    LinearGradient(
                        colors: [Theme.glow(lit ? 0.19 : 0.15), Theme.deep(lit ? 0.1 : 0.07)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .shadow(.inner(color: Color.white.opacity(0.2), radius: 0, x: 0, y: 1))
                    .shadow(.inner(color: Theme.shade.opacity(0.3), radius: 0, x: 0, y: -1))
                )
                .shadow(color: Theme.shade.opacity(0.35), radius: 7, x: 0, y: 6)
        )
        .overlay(
            shape.strokeBorder(selected ? Theme.selectedEdge : Color.clear, lineWidth: 1)
        )
    }

    /// A sunken slot: darker than the glass, shadowed along its top edge.
    func sunkenSlot(radius: CGFloat = Theme.slotRadius, edge: Color = Theme.hairline, opacity: Double = 0.4) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return background(
            shape.fill(
                Theme.well(opacity)
                    .shadow(.inner(color: Theme.shade.opacity(0.55), radius: 1.5, x: 0, y: 1))
            )
        )
        .overlay(shape.strokeBorder(edge, lineWidth: 1))
    }

    /// The grouped card behind rows and notes.
    func card() -> some View {
        sunkenSlot()
    }
}

/// The panel's glass: the OS blur, a navy base, the light gradient, an edge
/// lit from the top left and shaded at the bottom right, a faint cyan glow.
struct PanelGlass: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.windowRadius, style: .continuous)
        ZStack {
            VisualEffectBackground()
            shape.fill(
                Theme.glassBase
                    .shadow(.inner(color: Theme.glassInnerGlow, radius: 22))
            )
            shape.fill(Theme.glassGradient)
            shape.strokeBorder(Theme.edge, lineWidth: 1)
            shape
                .inset(by: 1)
                .strokeBorder(
                    LinearGradient(colors: [Theme.glassLightEdge, .clear], startPoint: .topLeading, endPoint: .center),
                    lineWidth: 1
                )
            shape
                .inset(by: 1)
                .strokeBorder(
                    LinearGradient(colors: [.clear, Theme.glassDarkEdge], startPoint: .center, endPoint: .bottomTrailing),
                    lineWidth: 1
                )
        }
        .clipShape(shape)
        .allowsHitTesting(false)
    }
}

/// The OS blur behind the window. Always the dark HUD material.
struct VisualEffectBackground: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        view.appearance = NSAppearance(named: .darkAqua)
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

/// A thin cyan line between rows.
struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 1)
    }
}

// MARK: - Button styles

/// Keycap buttons move down a point while pressed, with the light gone from their top edge.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed ? 1 : 0)
            .brightness(configuration.isPressed ? -0.04 : 0)
    }
}

/// A small pill keycap with text, like Brainwave's "Alla lästa".
struct PillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = Capsule(style: .continuous)
        configuration.label
            .font(Theme.mono(11, .medium))
            .foregroundStyle(Theme.text)
            .padding(.horizontal, 10)
            .frame(height: 24)
            .background(
                shape.fill(
                    LinearGradient(colors: [Theme.glow(0.14), Theme.deep(0.05)], startPoint: .top, endPoint: .bottom)
                        .shadow(.inner(color: Color.white.opacity(configuration.isPressed ? 0 : 0.18), radius: 0, x: 0, y: 1))
                        .shadow(.inner(color: Theme.shade.opacity(configuration.isPressed ? 0.5 : 0), radius: 1.5, x: 0, y: 1))
                )
                .shadow(color: Theme.shade.opacity(configuration.isPressed ? 0 : 0.45), radius: 0, x: 0, y: 2)
            )
            .overlay(shape.strokeBorder(Theme.keyEdge, lineWidth: 1))
            .offset(y: configuration.isPressed ? 1 : 0)
    }
}

/// A text link in cyan.
struct LinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.mono(11, .medium))
            .foregroundStyle(configuration.isPressed ? Theme.cyanHi : Theme.cyan)
    }
}
