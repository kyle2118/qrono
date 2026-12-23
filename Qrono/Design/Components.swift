import SwiftUI

/// Borderless icon button with hover, pressed, selected and disabled states.
struct IconButtonStyle: ButtonStyle {
    var isOn = false

    func makeBody(configuration: Configuration) -> some View {
        StateBody(configuration: configuration, isOn: isOn)
    }

    private struct StateBody: View {
        let configuration: Configuration
        let isOn: Bool
        @Environment(\.palette) private var palette
        @Environment(\.isEnabled) private var isEnabled
        @State private var hovering = false

        var body: some View {
            configuration.label
                .font(.qIcon)
                .labelStyle(.iconOnly)
                .foregroundStyle((!isEnabled ? palette.textDisabled : isOn ? palette.accentText : palette.textSecondary).color)
                .frame(width: Size.iconButton, height: Size.iconButton)
                .background(background, in: .rect(cornerRadius: Radius.control))
                .contentShape(.rect)
                .onHover { hovering = $0 }
        }

        private var background: Color {
            if !isEnabled { return .clear }
            if configuration.isPressed { return palette.pressed.color }
            if isOn { return palette.selection.color }
            return hovering ? palette.hover.color : .clear
        }
    }
}

/// Text button. `prominent` fills with the accent.
struct QButtonStyle: ButtonStyle {
    var prominent = false

    func makeBody(configuration: Configuration) -> some View {
        StateBody(configuration: configuration, prominent: prominent)
    }

    private struct StateBody: View {
        let configuration: Configuration
        let prominent: Bool
        @Environment(\.palette) private var palette
        @Environment(\.isEnabled) private var isEnabled
        @State private var hovering = false

        var body: some View {
            configuration.label
                .font(.qLabel)
                .foregroundStyle((!isEnabled ? palette.textDisabled : prominent ? palette.onAccent : palette.text).color)
                .padding(.horizontal, Space.md)
                .frame(height: Size.control)
                .background(background, in: .rect(cornerRadius: Radius.control))
                .overlay {
                    if !prominent || !isEnabled {
                        RoundedRectangle(cornerRadius: Radius.control).strokeBorder(palette.border.color)
                    }
                }
                .contentShape(.rect)
                .onHover { hovering = $0 }
        }

        private var background: Color {
            if !isEnabled { return palette.panel.color }
            if prominent {
                return palette.accent.mixed(with: palette.onAccent, configuration.isPressed ? 0.2 : hovering ? 0.1 : 0).color
            }
            return (configuration.isPressed ? palette.pressed : hovering ? palette.hover : palette.raised).color
        }
    }
}

/// A key combination drawn as a small keycap.
struct KeyCap: View {
    let text: String
    @Environment(\.palette) private var palette

    var body: some View {
        Text(text)
            .font(.qKey)
            .foregroundStyle(palette.textSecondary.color)
            .padding(.horizontal, Space.sm)
            .padding(.vertical, 2)
            .background(palette.raised.color, in: .rect(cornerRadius: Radius.control))
            .overlay { RoundedRectangle(cornerRadius: Radius.control).strokeBorder(palette.border.color) }
    }
}

struct Hairline: View {
    var axis = Axis.horizontal
    @Environment(\.palette) private var palette

    var body: some View {
        palette.border.color.frame(
            width: axis == .vertical ? Size.hairline : nil,
            height: axis == .horizontal ? Size.hairline : nil
        )
    }
}
