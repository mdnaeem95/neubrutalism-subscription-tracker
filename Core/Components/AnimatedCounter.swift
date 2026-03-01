import SwiftUI

struct AnimatedCounter: View {
    let value: Decimal
    var currencyCode: String = "USD"
    var font: Font = .neuDisplay
    var color: Color = .neuText

    @State private var displayedValue: Decimal = 0

    var body: some View {
        Text(formattedValue)
            .font(font)
            .foregroundStyle(color)
            .contentTransition(.numericText(value: Double(truncating: displayedValue as NSDecimalNumber)))
            .accessibilityLabel(formattedValue)
            .onChange(of: value) { _, newValue in
                if NeuDesign.reduceMotion {
                    displayedValue = newValue
                } else {
                    withAnimation(NeuDesign.springAnimation) {
                        displayedValue = newValue
                    }
                }
            }
            .onAppear {
                if NeuDesign.reduceMotion {
                    displayedValue = value
                } else {
                    withAnimation(NeuDesign.springAnimation) {
                        displayedValue = value
                    }
                }
            }
    }

    private var formattedValue: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currencyCode
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: displayedValue as NSDecimalNumber) ?? "$0.00"
    }
}

#Preview {
    VStack(spacing: 16) {
        AnimatedCounter(value: 127.43)
        AnimatedCounter(value: 1549.99, font: .neuH1, color: .neuPrimary)
    }
    .padding()
    .background(Color.neuBackground)
}
