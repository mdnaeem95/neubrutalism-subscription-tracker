import SwiftUI

enum NeuDesign {
    // MARK: - Borders
    static let borderWidth: CGFloat = 3
    static let borderColor: Color = Color.neuText

    // MARK: - Shadows
    static let shadowOffset: CGSize = CGSize(width: 4, height: 4)
    static let shadowColor: Color = Color.neuText

    // MARK: - Corners
    static let cornerRadius: CGFloat = 12

    // MARK: - Spacing
    static let spacingXS: CGFloat = 4
    static let spacingSM: CGFloat = 8
    static let spacingMD: CGFloat = 16
    static let spacingLG: CGFloat = 24
    static let spacingXL: CGFloat = 32

    // MARK: - Card
    static let cardPadding: CGFloat = 16
    static let cardBorderWidth: CGFloat = 3
    static let cardShadowOffset: CGSize = CGSize(width: 4, height: 4)

    // MARK: - Button
    static let buttonHeight: CGFloat = 52
    static let buttonBorderWidth: CGFloat = 3
    static let buttonShadowOffset: CGSize = CGSize(width: 3, height: 3)

    // MARK: - Animation
    static let springResponse: Double = 0.4
    static let springDamping: Double = 0.75
    static let buttonSpringResponse: Double = 0.3
    static let buttonSpringDamping: Double = 0.6

    // MARK: - Reduce Motion

    @MainActor
    static var reduceMotion: Bool {
        UIAccessibility.isReduceMotionEnabled
    }

    @MainActor
    static var springAnimation: Animation {
        reduceMotion ? .default : .spring(response: springResponse, dampingFraction: springDamping)
    }

    @MainActor
    static var buttonSpringAnimation: Animation {
        reduceMotion ? .default : .spring(response: buttonSpringResponse, dampingFraction: buttonSpringDamping)
    }
}
