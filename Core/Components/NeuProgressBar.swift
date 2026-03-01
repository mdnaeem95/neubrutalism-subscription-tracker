import SwiftUI

struct NeuProgressBar: View {
    let progress: Double // 0.0 to 1.0
    var height: CGFloat = 24

    private var progressColor: Color {
        switch progress {
        case ..<0.7: .neuAccent
        case 0.7..<0.9: .neuWarning
        default: .neuDanger
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .fill(Color.neuSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                            .stroke(Color.neuText, lineWidth: 2)
                    )

                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                    .fill(progressColor)
                    .frame(width: max(0, geometry.size.width * min(progress, 1.0)))
                    .overlay(
                        RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                            .stroke(Color.neuText, lineWidth: 2)
                    )
                    .animation(NeuDesign.springAnimation, value: progress)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Progress")
        .accessibilityValue("\(Int(min(progress, 1.0) * 100)) percent")
    }
}

#Preview {
    VStack(spacing: 16) {
        NeuProgressBar(progress: 0.3)
        NeuProgressBar(progress: 0.75)
        NeuProgressBar(progress: 0.95)
        NeuProgressBar(progress: 1.2)
    }
    .padding()
    .background(Color.neuBackground)
}
