import SwiftUI

struct NeuTag: View {
    let text: String
    var color: Color = .neuSecondary
    var textColor: Color = .white
    var icon: String? = nil

    var body: some View {
        HStack(spacing: NeuDesign.spacingXS) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .bold))
            }

            Text(text.uppercased())
                .font(.neuOverline)
                .tracking(1)
        }
        .foregroundStyle(textColor)
        .padding(.horizontal, NeuDesign.spacingSM)
        .padding(.vertical, NeuDesign.spacingXS)
        .background(color)
        .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                .stroke(Color.neuText, lineWidth: 2)
        )
    }
}

#Preview {
    HStack(spacing: 8) {
        NeuTag(text: "Monthly", color: .neuSecondary)
        NeuTag(text: "Active", color: .neuAccent)
        NeuTag(text: "Trial", color: .neuWarning, textColor: .neuText)
        NeuTag(text: "Cancelled", color: .neuDanger)
    }
    .padding()
    .background(Color.neuBackground)
}
