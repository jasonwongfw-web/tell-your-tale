#if DEBUG
import UIKit

/// Simple hand-drawn-style placeholder illustrations for the debug-only
/// "Seed Example" demo tale - not real AI-generated art (that requires
/// Apple Intelligence-capable hardware), just enough visual polish to
/// demo what a finished storybook looks like.
enum DemoArt {
    case lantern, forest, dragon, celebration

    static func render(_ scene: DemoArt) -> Data {
        let size = CGSize(width: 480, height: 320)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            let cg = context.cgContext

            UIColor(red: 0.18, green: 0.14, blue: 0.32, alpha: 1).setFill()
            cg.fill(rect)

            switch scene {
            case .lantern:
                drawCircle(cg, center: CGPoint(x: 240, y: 150), radius: 46, color: .systemYellow)
                drawCircle(cg, center: CGPoint(x: 240, y: 150), radius: 70, color: UIColor.systemYellow.withAlphaComponent(0.25))
                drawRoundedRect(cg, rect: CGRect(x: 225, y: 196, width: 30, height: 60), color: UIColor.white.withAlphaComponent(0.8))
            case .forest:
                for (x, h) in [(80, 180), (180, 230), (280, 190), (380, 210)] {
                    drawTriangle(cg, apex: CGPoint(x: CGFloat(x), y: CGFloat(320 - h)), base: 90, height: CGFloat(h), color: .systemGreen)
                }
            case .dragon:
                drawCircle(cg, center: CGPoint(x: 240, y: 190), radius: 90, color: .systemPurple)
                drawCircle(cg, center: CGPoint(x: 190, y: 160), radius: 10, color: .black)
                drawCircle(cg, center: CGPoint(x: 290, y: 160), radius: 10, color: .black)
                drawRoundedRect(cg, rect: CGRect(x: 310, y: 120, width: 60, height: 20), color: .white.withAlphaComponent(0.6))
            case .celebration:
                drawCircle(cg, center: CGPoint(x: 150, y: 200), radius: 40, color: .systemOrange)
                drawCircle(cg, center: CGPoint(x: 240, y: 170), radius: 40, color: .systemPink)
                drawCircle(cg, center: CGPoint(x: 330, y: 200), radius: 40, color: .systemTeal)
            }
        }
        return image.pngData() ?? Data()
    }

    private static func drawCircle(_ cg: CGContext, center: CGPoint, radius: CGFloat, color: UIColor) {
        color.setFill()
        cg.fillEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }

    private static func drawRoundedRect(_ cg: CGContext, rect: CGRect, color: UIColor) {
        color.setFill()
        UIBezierPath(roundedRect: rect, cornerRadius: 8).fill()
    }

    private static func drawTriangle(_ cg: CGContext, apex: CGPoint, base: CGFloat, height: CGFloat, color: UIColor) {
        let path = UIBezierPath()
        path.move(to: apex)
        path.addLine(to: CGPoint(x: apex.x - base / 2, y: apex.y + height))
        path.addLine(to: CGPoint(x: apex.x + base / 2, y: apex.y + height))
        path.close()
        color.setFill()
        path.fill()
    }
}
#endif
