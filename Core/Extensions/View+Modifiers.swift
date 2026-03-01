import SwiftUI

extension View {
    func neuShadow(
        offset: CGSize = NeuDesign.shadowOffset,
        color: Color = Color.neuText
    ) -> some View {
        self.shadow(color: color, radius: 0, x: offset.width, y: offset.height)
    }

    func neuBorder(
        width: CGFloat = NeuDesign.borderWidth,
        color: Color = Color.neuText,
        cornerRadius: CGFloat = NeuDesign.cornerRadius
    ) -> some View {
        self.overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(color, lineWidth: width)
        )
    }
}
