import SwiftUI

struct NeuEmptyState: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: NeuDesign.spacingMD) {
            Image(systemName: icon)
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(Color.neuPrimary)

            Text(title)
                .font(.neuH2)
                .foregroundStyle(Color.neuText)

            Text(message)
                .font(.neuBody)
                .foregroundStyle(Color.neuTextSecondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .neuButtonStyle(.primary, fullWidth: false)
                    .padding(.top, NeuDesign.spacingSM)
            }
        }
        .padding(NeuDesign.spacingXL)
    }
}

#Preview {
    NeuEmptyState(
        icon: "creditcard",
        title: "No Subscriptions",
        message: "Add your first subscription to start tracking your spending.",
        actionTitle: "Add Subscription"
    ) {}
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.neuBackground)
}
