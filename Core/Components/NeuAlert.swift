import SwiftUI

struct NeuAlert: ViewModifier {
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let primaryAction: NeuAlertAction
    var secondaryAction: NeuAlertAction? = nil

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                            .onTapGesture { isPresented = false }

                        VStack(spacing: NeuDesign.spacingMD) {
                            Text(title)
                                .font(.neuH2)
                                .foregroundStyle(Color.neuText)

                            Text(message)
                                .font(.neuBody)
                                .foregroundStyle(Color.neuTextSecondary)
                                .multilineTextAlignment(.center)

                            HStack(spacing: NeuDesign.spacingSM) {
                                if let secondaryAction {
                                    Button(secondaryAction.title) {
                                        secondaryAction.handler()
                                        isPresented = false
                                    }
                                    .neuButtonStyle(.outline, fullWidth: true)
                                }

                                Button(primaryAction.title) {
                                    primaryAction.handler()
                                    isPresented = false
                                }
                                .neuButtonStyle(primaryAction.variant, fullWidth: true)
                            }
                        }
                        .neuCard()
                        .padding(.horizontal, NeuDesign.spacingLG)
                        .transition(.scale.combined(with: .opacity))
                    }
                    .animation(
                        .spring(response: NeuDesign.springResponse, dampingFraction: NeuDesign.springDamping),
                        value: isPresented
                    )
                }
            }
    }
}

struct NeuAlertAction {
    let title: String
    let variant: NeuButtonVariant
    let handler: () -> Void

    init(_ title: String, variant: NeuButtonVariant = .primary, handler: @escaping () -> Void = {}) {
        self.title = title
        self.variant = variant
        self.handler = handler
    }
}

extension View {
    func neuAlert(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        primaryAction: NeuAlertAction,
        secondaryAction: NeuAlertAction? = nil
    ) -> some View {
        modifier(NeuAlert(
            isPresented: isPresented,
            title: title,
            message: message,
            primaryAction: primaryAction,
            secondaryAction: secondaryAction
        ))
    }
}

#Preview {
    Color.neuBackground
        .ignoresSafeArea()
        .neuAlert(
            isPresented: .constant(true),
            title: "Delete Subscription?",
            message: "This action cannot be undone.",
            primaryAction: NeuAlertAction("Delete", variant: .danger),
            secondaryAction: NeuAlertAction("Cancel", variant: .outline)
        )
}
