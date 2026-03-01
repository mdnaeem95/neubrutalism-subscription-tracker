import SwiftUI

extension Font {
    static func spaceMono(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .bold, .heavy, .black, .semibold:
            return .custom("SpaceMono-Bold", size: size)
        default:
            return .custom("SpaceMono-Regular", size: size)
        }
    }

    // MARK: - Semantic Styles
    static let neuDisplay = Font.custom("SpaceMono-Bold", size: 32)
    static let neuH1 = Font.custom("SpaceMono-Bold", size: 24)
    static let neuH2 = Font.custom("SpaceMono-Bold", size: 20)
    static let neuH3 = Font.custom("SpaceMono-Bold", size: 17)
    static let neuBody = Font.custom("SpaceMono-Regular", size: 15)
    static let neuCaption = Font.custom("SpaceMono-Regular", size: 13)
    static let neuOverline = Font.custom("SpaceMono-Bold", size: 11)
}
