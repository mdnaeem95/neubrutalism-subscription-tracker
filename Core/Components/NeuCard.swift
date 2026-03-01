import SwiftUI

struct NeuCard<Content: View>: View {
    let backgroundColor: Color
    @ViewBuilder let content: () -> Content

    init(
        backgroundColor: Color = .neuSurface,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.backgroundColor = backgroundColor
        self.content = content
    }

    var body: some View {
        content()
            .padding(NeuDesign.cardPadding)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .stroke(Color.neuText, lineWidth: NeuDesign.cardBorderWidth)
            )
            .background(
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .fill(Color.neuText)
                    .offset(x: NeuDesign.cardShadowOffset.width, y: NeuDesign.cardShadowOffset.height)
            )
    }
}

// MARK: - View Modifier

struct NeuCardModifier: ViewModifier {
    var backgroundColor: Color = .neuSurface

    func body(content: Content) -> some View {
        content
            .padding(NeuDesign.cardPadding)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .stroke(Color.neuText, lineWidth: NeuDesign.cardBorderWidth)
            )
            .background(
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .fill(Color.neuText)
                    .offset(x: NeuDesign.cardShadowOffset.width, y: NeuDesign.cardShadowOffset.height)
            )
    }
}

extension View {
    func neuCard(backgroundColor: Color = .neuSurface) -> some View {
        modifier(NeuCardModifier(backgroundColor: backgroundColor))
    }
}

#Preview {
    VStack(spacing: 20) {
        NeuCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Monthly Burn")
                    .font(.neuH3)
                Text("$127.43")
                    .font(.neuDisplay)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }

        Text("Using modifier")
            .font(.neuBody)
            .frame(maxWidth: .infinity)
            .neuCard(backgroundColor: .neuPrimary)
    }
    .padding()
    .background(Color.neuBackground)
}
