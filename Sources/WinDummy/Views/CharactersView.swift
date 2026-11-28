import SwiftUI

/// Where to find @, |, \, { } and friends on the keyboard in use.
/// Click a character to type it, star it to keep it at the top.
struct CharactersView: View {
    @EnvironmentObject private var model: PanelModel
    @EnvironmentObject private var keyboard: KeyboardCharacters
    @FocusState private var searchFocused: Bool

    /// Six small cells across: the character only. Its keys show in the hint line above the grid.
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)

    private var filtered: [SpecialCharacter] {
        let query = model.charactersQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return Characters.all }
        return Characters.all.filter { $0.matches(query) }
    }

    private var favorites: [SpecialCharacter] {
        keyboard.favorites.compactMap { favorite in
            filtered.first { $0.character == favorite }
        }
    }

    private var others: [SpecialCharacter] {
        filtered.filter { !keyboard.isFavorite($0.character) }
    }

    var body: some View {
        VStack(spacing: 8) {
            SearchField(text: $model.charactersQuery, prompt: "Search, for example “@” or “pipe”", focused: $searchFocused)

            if filtered.isEmpty {
                EmptyState(
                    symbol: "character",
                    title: "No matches",
                    message: "Try the character itself, like “|”,\nor its name, like “backslash”."
                )
            } else {
                CharacterHint()
                    .padding(.horizontal, Theme.sidePadding)
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if model.charactersQuery.isEmpty {
                            LayoutInfo()
                        }
                        if !favorites.isEmpty {
                            section("Favorites", symbol: "star.fill", characters: favorites)
                        }
                        if !others.isEmpty {
                            section(favorites.isEmpty ? "Characters" : "All characters",
                                    symbol: "character.cursor.ibeam", characters: others)
                        }
                    }
                    .padding(.horizontal, Theme.sidePadding)
                    .padding(.bottom, 12)
                }
            }
        }
        .onAppear {
            searchFocused = true
        }
        .onChange(of: model.openCount) { _, _ in
            searchFocused = true
        }
    }

    private func section(_ title: String, symbol: String, characters: [SpecialCharacter]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(title: title, symbol: symbol, symbolColor: title == "Favorites" ? Theme.amber : Theme.text3)
                .padding(.leading, 4)

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(characters) { character in
                    CharacterTile(character: character)
                }
            }
        }
    }
}

/// The keys for the character under the pointer, in a line of fixed height that
/// stays above the grid while it scrolls. A quiet label when no card is hovered.
private struct CharacterHint: View {
    @EnvironmentObject private var keyboard: KeyboardCharacters
    @EnvironmentObject private var hover: HoverTracker

    private var hovered: SpecialCharacter? {
        guard let id = hover.hoveredID, id.hasPrefix(CharacterTile.hoverPrefix) else { return nil }
        let character = String(id.dropFirst(CharacterTile.hoverPrefix.count))
        return Characters.all.first { $0.character == character }
    }

    var body: some View {
        // Two layers that stay in place; only their opacity changes, so fast
        // pointer moves never pile up insert and remove transitions.
        ZStack(alignment: .leading) {
            Text("Point at a character to see its keys")
                .font(Theme.display(10.5, .semibold))
                .tracking(1.6)
                .textCase(.uppercase)
                .foregroundStyle(Theme.text3)
                .lineLimit(1)
                .opacity(hovered == nil ? 1 : 0)

            HStack(spacing: 8) {
                if let character = hovered {
                    Text(verbatim: character.character)
                        .font(Theme.mono(17, .medium))
                        .foregroundStyle(Theme.ink)
                        .frame(minWidth: 18)
                    Text(character.name)
                        .font(Theme.mono(11))
                        .foregroundStyle(Theme.text2)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer(minLength: 6)
                    if let recipe = keyboard.recipes[character.character] {
                        HStack(spacing: 4) {
                            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                                if index > 0 {
                                    Text("then")
                                        .font(Theme.mono(10.5))
                                        .foregroundStyle(Theme.text3)
                                }
                                KeyCap(step)
                            }
                        }
                    } else {
                        Text("Not on this keyboard")
                            .font(Theme.mono(11))
                            .foregroundStyle(Theme.text3)
                    }
                }
            }
            .opacity(hovered == nil ? 0 : 1)
        }
        .frame(maxWidth: .infinity, minHeight: 28, maxHeight: 28, alignment: .leading)
        .padding(.horizontal, 4)
        .animation(Theme.hoverAnimation, value: hovered == nil)
        .accessibilityHidden(true)
    }
}

private struct LayoutInfo: View {
    @EnvironmentObject private var model: PanelModel
    @EnvironmentObject private var keyboard: KeyboardCharacters

    private var hasDeadKeys: Bool {
        keyboard.recipes.values.contains(where: \.isDeadKey)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label {
                Text(keyboard.layoutName.isEmpty ? "Your keyboard" : keyboard.layoutName)
                    .font(Theme.display(13, .semibold))
                    .foregroundStyle(Theme.ink)
            } icon: {
                Image(systemName: "keyboard")
                    .font(Theme.symbol(11, .semibold))
                    .foregroundStyle(Theme.cyan)
            }
            Text("AltGr on Windows is ⌥ Option on the Mac. Star a character to keep it at the top.")
            if model.canDirectPaste {
                Text("Click a character to type it where your cursor is.")
            } else {
                Text("Click a character to copy it, then press ⌘V. Turn on direct paste below and it is typed for you.")
            }
            if hasDeadKeys {
                Text("Two keys means: press the first, let go, then press the second.")
            }
        }
        .font(Theme.mono(11))
        .foregroundStyle(Theme.text2)
        .lineSpacing(2)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .card()
    }
}

private struct CharacterTile: View {
    static let hoverPrefix = "char-"

    let character: SpecialCharacter

    @EnvironmentObject private var model: PanelModel
    @EnvironmentObject private var keyboard: KeyboardCharacters
    @EnvironmentObject private var hover: HoverTracker

    private var hoverID: String { Self.hoverPrefix + character.character }
    private var isHovered: Bool { hover.hoveredID == hoverID }
    private var isFavorite: Bool { keyboard.isFavorite(character.character) }

    /// The keys in words, for the tooltip and VoiceOver, so they are not hover-only.
    private var keysDescription: String {
        guard let recipe = keyboard.recipes[character.character] else { return "Not on this keyboard" }
        return recipe.steps.joined(separator: " then ")
    }

    var body: some View {
        Button {
            model.onTypeCharacter(character.character)
        } label: {
            Text(verbatim: character.character)
                .font(Theme.mono(20, .medium))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .raisedPlate(radius: 12, lit: isHovered)
                .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(PressStyle())
        .animation(Theme.hoverAnimation, value: isHovered)
        // The star sits in the corner: always shown (amber) on favourites, on hover for the rest.
        .overlay(alignment: .topTrailing) {
            if isHovered || isFavorite {
                Button {
                    keyboard.toggleFavorite(character.character)
                } label: {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(Theme.symbol(8.5, .semibold))
                        .foregroundStyle(isFavorite ? Theme.amber : Theme.text2)
                        .padding(4)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(isFavorite ? "Remove from favorites" : "Add to favorites")
            }
        }
        .contextMenu {
            Button(isFavorite ? "Remove from favorites" : "Add to favorites") {
                keyboard.toggleFavorite(character.character)
            }
            Button("Copy") {
                model.onCopyCharacter(character.character)
            }
        }
        .onPointerHover { isHovering in
            hover.update(hoverID, isHovering: isHovering)
        }
        .help("\(character.name): \(keysDescription)")
        .accessibilityLabel("\(character.name), \(keysDescription)\(isFavorite ? ", favorite" : "")")
    }
}
