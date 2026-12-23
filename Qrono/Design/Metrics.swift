import SwiftUI

/// Spacing scale, in points.
enum Space {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum Radius {
    static let control: CGFloat = 6
    static let card: CGFloat = 10
}

enum Size {
    static let hairline: CGFloat = 1
    static let focusRing: CGFloat = 2
    static let iconButton: CGFloat = 24
    static let control: CGFloat = 26
    static let panelHeader: CGFloat = 34
    static let resizeGrip: CGFloat = 9
    static let mark: CGFloat = 72
    static let window = CGSize(width: 1280, height: 800)
    static let minWindow = CGSize(width: 760, height: 480)
    static let settings = CGSize(width: 580, height: 400)
}

/// Type scale. System fonts only.
extension Font {
    static let qTitle = Font.system(size: 20, weight: .semibold)
    static let qHeading = Font.system(size: 13, weight: .semibold)
    static let qBody = Font.system(size: 13)
    static let qLabel = Font.system(size: 12, weight: .medium)
    static let qCaption = Font.system(size: 11)
    static let qKey = Font.system(size: 12, weight: .medium, design: .rounded)
    static let qIcon = Font.system(size: 13, weight: .medium)
    static let qPanelIcon = Font.system(size: 22, weight: .light)
}
