import SwiftUI

struct NeuTextField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default
    var isError: Bool = false
    var errorMessage: String = ""

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingXS) {
            if !label.isEmpty {
                Text(label.uppercased())
                    .font(.neuOverline)
                    .foregroundStyle(Color.neuTextSecondary)
                    .tracking(1.5)
            }

            HStack {
                TextField(placeholder, text: $text)
                    .font(.neuBody)
                    .keyboardType(keyboardType)
                    .focused($isFocused)

                if !text.isEmpty {
                    Button {
                        text = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.neuTextSecondary)
                    }
                }
            }
            .padding(NeuDesign.spacingMD)
            .background(Color.neuSurface)
            .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .stroke(
                        isError ? Color.neuDanger : (isFocused ? Color.neuSecondary : Color.neuText),
                        lineWidth: NeuDesign.borderWidth
                    )
            )

            if isError && !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.neuCaption)
                    .foregroundStyle(Color.neuDanger)
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        NeuTextField(
            label: "Subscription Name",
            text: .constant("Netflix"),
            placeholder: "Enter name..."
        )

        NeuTextField(
            label: "Amount",
            text: .constant(""),
            placeholder: "$0.00",
            keyboardType: .decimalPad
        )

        NeuTextField(
            label: "Name",
            text: .constant(""),
            placeholder: "Required",
            isError: true,
            errorMessage: "Name is required"
        )
    }
    .padding()
    .background(Color.neuBackground)
}
