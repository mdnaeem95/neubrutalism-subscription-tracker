import SwiftUI

struct NeuToggle: View {
    let label: String
    @Binding var isOn: Bool
    var description: String? = nil

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.neuBody)
                    .foregroundStyle(Color.neuText)

                if let description {
                    Text(description)
                        .font(.neuCaption)
                        .foregroundStyle(Color.neuTextSecondary)
                }
            }

            Spacer()

            Button {
                withAnimation(.spring(response: NeuDesign.buttonSpringResponse, dampingFraction: NeuDesign.buttonSpringDamping)) {
                    isOn.toggle()
                }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isOn ? Color.neuAccent : Color.neuSurface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.neuText, lineWidth: 2)
                        )
                        .frame(width: 52, height: 32)

                    Circle()
                        .fill(Color.neuSurface)
                        .overlay(
                            Circle()
                                .stroke(Color.neuText, lineWidth: 2)
                        )
                        .frame(width: 26, height: 26)
                        .offset(x: isOn ? 11 : -11)
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        NeuToggle(label: "Auto-renew", isOn: .constant(true))
        NeuToggle(
            label: "Reminders",
            isOn: .constant(false),
            description: "Get notified before renewals"
        )
    }
    .padding()
    .background(Color.neuBackground)
}
