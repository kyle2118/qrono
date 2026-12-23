import SwiftUI

struct AppearanceSettings: View {
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Space.md), count: 3)

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: Space.xl) {
            VStack(alignment: .leading, spacing: Space.sm) {
                Text("Appearance").font(.qHeading)
                Picker("Appearance", selection: $model.appearance) {
                    ForEach(Appearance.allCases) { Text($0.name).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                Text("System follows the appearance set in macOS System Settings.")
                    .font(.qCaption).foregroundStyle(palette.textTertiary.color)
            }
            VStack(alignment: .leading, spacing: Space.sm) {
                Text("Theme").font(.qHeading)
                LazyVGrid(columns: columns, spacing: Space.md) {
                    ForEach(Theme.allCases) { ThemeCard(theme: $0) }
                }
            }
        }
    }
}

/// A miniature window in the theme's own colors, in the current appearance.
private struct ThemeCard: View {
    let theme: Theme
    @Environment(AppModel.self) private var model
    @Environment(\.palette) private var palette

    var body: some View {
        let isSelected = model.theme == theme
        Button { model.theme = theme } label: {
            VStack(alignment: .leading, spacing: Space.sm) {
                preview(Palette(theme: theme, isDark: palette.isDark))
                HStack(spacing: Space.xs) {
                    Text(theme.name).font(.qLabel).foregroundStyle(palette.text.color).lineLimit(1)
                    Spacer(minLength: 0)
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.qLabel).foregroundStyle(palette.accentText.color)
                    }
                }
            }
            .padding(Space.sm)
            .background(palette.panel.color, in: .rect(cornerRadius: Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.card).strokeBorder(
                    (isSelected ? palette.focus : palette.border).color,
                    lineWidth: isSelected ? Size.focusRing : Size.hairline
                )
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(theme.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func preview(_ p: Palette) -> some View {
        func bar(_ color: RGB, _ width: CGFloat) -> some View {
            Capsule().fill(color.color).frame(width: width, height: 4)
        }
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                bar(p.textSecondary, 26)
                bar(p.textTertiary, 18)
                bar(p.textTertiary, 22)
            }
            .padding(Space.sm)
            .frame(width: 48, alignment: .leading)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(p.panel.color)
            p.border.color.frame(width: Size.hairline)
            VStack(alignment: .leading, spacing: 6) {
                bar(p.text, 48)
                bar(p.textSecondary, 36)
                Spacer(minLength: 0)
                RoundedRectangle(cornerRadius: 3).fill(p.accent.color).frame(width: 30, height: 12)
            }
            .padding(Space.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(p.workspace.color)
        }
        .frame(height: 64)
        .clipShape(.rect(cornerRadius: Radius.control))
        .overlay { RoundedRectangle(cornerRadius: Radius.control).strokeBorder(p.border.color) }
    }
}
