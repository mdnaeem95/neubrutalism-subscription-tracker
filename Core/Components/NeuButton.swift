import SwiftUI

enum NeuButtonVariant {
    case primary
    case secondary
    case danger
    case outline

    var backgroundColor: Color {
        switch self {
        case .primary: .neuPrimary
        case .secondary: .neuSecondary
        case .danger: .neuDanger
        case .outline: .neuSurface
        }
    }

    var foregroundColor: Color {
        switch self {
        case .primary, .secondary, .danger: .white
        case .outline: .neuText
        }
    }
}

struct NeuButtonStyle: ButtonStyle {
    let variant: NeuButtonVariant
    let fullWidth: Bool

    init(variant: NeuButtonVariant = .primary, fullWidth: Bool = true) {
        self.variant = variant
        self.fullWidth = fullWidth
    }

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed

        configuration.label
            .font(.neuH3)
            .foregroundStyle(variant.foregroundColor)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(height: NeuDesign.buttonHeight)
            .padding(.horizontal, NeuDesign.spacingMD)
            .background(variant.backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .stroke(Color.neuText, lineWidth: NeuDesign.buttonBorderWidth)
            )
            .background(
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .fill(Color.neuText)
                    .offset(
                        x: pressed ? 0 : NeuDesign.buttonShadowOffset.width,
                        y: pressed ? 0 : NeuDesign.buttonShadowOffset.height
                    )
            )
            .offset(
                x: pressed ? NeuDesign.buttonShadowOffset.width : 0,
                y: pressed ? NeuDesign.buttonShadowOffset.height : 0
            )
            .animation(NeuDesign.buttonSpringAnimation, value: pressed)
    }
}

extension View {
    func neuButtonStyle(_ variant: NeuButtonVariant = .primary, fullWidth: Bool = true) -> some View {
        self.buttonStyle(NeuButtonStyle(variant: variant, fullWidth: fullWidth))
    }
}

#Preview {
    VStack(spacing: 20) {
        Button("Add Subscription") {}
            .neuButtonStyle(.primary)

        Button("View Details") {}
            .neuButtonStyle(.secondary)

        Button("Cancel") {}
            .neuButtonStyle(.danger)

        Button("Outlined") {}
            .neuButtonStyle(.outline)

        Button("Compact") {}
            .neuButtonStyle(.primary, fullWidth: false)
    }
    .padding()
    .background(Color.neuBackground)
}
