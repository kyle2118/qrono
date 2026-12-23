import SwiftUI

/// The Qrono symbol, drawn from the geometry of `assets/qrono-symbol.svg` (100 × 100 view box).
struct QronoMark: View {
    private static let gradient = Gradient(stops: [
        .init(color: RGB(0x2196F3).color, location: 0),
        .init(color: RGB(0x665FF0).color, location: 0.38),
        .init(color: RGB(0xA35CE7).color, location: 0.68),
        .init(color: RGB(0xF08A31).color, location: 1),
    ])

    private static let nodes: [(x: Double, y: Double, color: RGB)] = [
        (24, 22, RGB(0x2196F3)), (76, 22, RGB(0x557CF1)), (76, 50, RGB(0x805FEB)),
        (24, 50, RGB(0x9D5DE4)), (24, 78, RGB(0xC46BBF)), (76, 78, RGB(0xF08A31)),
    ]

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 100
            context.scaleBy(x: scale, y: scale)
            var track = Path()
            track.move(to: CGPoint(x: 24, y: 22))
            track.addLine(to: CGPoint(x: 76, y: 22))
            track.addCurve(to: CGPoint(x: 76, y: 50), control1: CGPoint(x: 88, y: 22), control2: CGPoint(x: 88, y: 50))
            track.addLine(to: CGPoint(x: 24, y: 50))
            track.addCurve(to: CGPoint(x: 24, y: 78), control1: CGPoint(x: 12, y: 50), control2: CGPoint(x: 12, y: 78))
            track.addLine(to: CGPoint(x: 76, y: 78))
            context.stroke(
                track,
                with: .linearGradient(Self.gradient, startPoint: CGPoint(x: 20, y: 25), endPoint: CGPoint(x: 80, y: 75)),
                style: StrokeStyle(lineWidth: 7.2, lineCap: .round, lineJoin: .round)
            )
            for node in Self.nodes {
                let dot = CGRect(x: node.x - 7.1, y: node.y - 7.1, width: 14.2, height: 14.2)
                context.fill(Path(ellipseIn: dot), with: .color(node.color.color))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
