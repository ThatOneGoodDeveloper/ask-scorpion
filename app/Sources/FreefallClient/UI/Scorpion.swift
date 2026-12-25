import CoreGraphics
import SwiftUI

/// The Scorpion: Ask Scorpion's companion, drawn from limbs and body segments into one outline.
/// In a 28 pt box it faces up and to the left, so its claws reach for the point it shows.
public struct ScorpionShape: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        let k = rect.width / 28
        var place = CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: k, y: k)
        return Path(Self.companion.copy(using: &place) ?? Self.companion)
    }

    /// 28 pt box, turned 45 degrees.
    static let companion = outline(angle: -.pi / 4, scale: 16.2, centre: CGPoint(x: 14.33, y: 14.33))
    /// 18 pt box, upright: the menu bar.
    public static let upright = outline(angle: 0, scale: 11.2, centre: CGPoint(x: 9, y: 8.74))

    /// Lines with a width, in units from -1 to 1 with the claws up.
    private static let limbs: [([CGPoint], CGFloat)] = [
        ([CGPoint(x: -0.100, y: 0.080), CGPoint(x: -0.352, y: -0.020), CGPoint(x: -0.520, y: -0.020)], 0.085),
        ([CGPoint(x: -0.100, y: 0.210), CGPoint(x: -0.382, y: 0.125), CGPoint(x: -0.570, y: 0.260)], 0.085),
        ([CGPoint(x: -0.100, y: 0.340), CGPoint(x: -0.352, y: 0.272), CGPoint(x: -0.520, y: 0.560)], 0.085),
        ([CGPoint(x: -0.100, y: -0.020), CGPoint(x: -0.360, y: -0.070), CGPoint(x: -0.450, y: -0.270)], 0.13),
        ([CGPoint(x: -0.520, y: -0.440), CGPoint(x: -0.550, y: -0.580), CGPoint(x: -0.450, y: -0.660)], 0.095),
        ([CGPoint(x: -0.400, y: -0.450), CGPoint(x: -0.340, y: -0.550), CGPoint(x: -0.370, y: -0.630)], 0.085),
        ([CGPoint(x: 0.100, y: 0.080), CGPoint(x: 0.352, y: -0.020), CGPoint(x: 0.520, y: -0.020)], 0.085),
        ([CGPoint(x: 0.100, y: 0.210), CGPoint(x: 0.382, y: 0.125), CGPoint(x: 0.570, y: 0.260)], 0.085),
        ([CGPoint(x: 0.100, y: 0.340), CGPoint(x: 0.352, y: 0.272), CGPoint(x: 0.520, y: 0.560)], 0.085),
        ([CGPoint(x: 0.100, y: -0.020), CGPoint(x: 0.360, y: -0.070), CGPoint(x: 0.450, y: -0.270)], 0.13),
        ([CGPoint(x: 0.520, y: -0.440), CGPoint(x: 0.550, y: -0.580), CGPoint(x: 0.450, y: -0.660)], 0.095),
        ([CGPoint(x: 0.400, y: -0.450), CGPoint(x: 0.340, y: -0.550), CGPoint(x: 0.370, y: -0.630)], 0.085),
        ([CGPoint(x: 0.500, y: 0.380), CGPoint(x: 0.500, y: 0.270), CGPoint(x: 0.400, y: 0.210)], 0.085)
    ]
    private static let segments: [CGRect] = [
        CGRect(x: -0.600, y: -0.520, width: 0.260, height: 0.300),
        CGRect(x: 0.340, y: -0.520, width: 0.260, height: 0.300),
        CGRect(x: -0.190, y: -0.110, width: 0.380, height: 0.300),
        CGRect(x: -0.180, y: 0.080, width: 0.360, height: 0.220),
        CGRect(x: -0.155, y: 0.220, width: 0.310, height: 0.200),
        CGRect(x: -0.125, y: 0.350, width: 0.250, height: 0.180),
        CGRect(x: -0.065, y: 0.475, width: 0.190, height: 0.190),
        CGRect(x: 0.061, y: 0.571, width: 0.178, height: 0.178),
        CGRect(x: 0.217, y: 0.587, width: 0.166, height: 0.166),
        CGRect(x: 0.353, y: 0.513, width: 0.154, height: 0.154),
        CGRect(x: 0.419, y: 0.389, width: 0.142, height: 0.142)
    ]

    private static func outline(angle: CGFloat, scale: CGFloat, centre: CGPoint) -> CGPath {
        var body: CGPath = CGMutablePath()
        for r in segments {
            body = body.union(CGPath(ellipseIn: r, transform: nil))
        }
        for (points, width) in limbs {
            let line = CGMutablePath()
            line.addLines(between: points)
            body = body.union(line.copy(strokingWithWidth: width, lineCap: .round, lineJoin: .round, miterLimit: 4))
        }
        var place = CGAffineTransform(translationX: centre.x, y: centre.y).rotated(by: angle).scaledBy(x: scale, y: scale)
        return body.copy(using: &place) ?? body
    }
}

/// The colours that run across the scorpion: cyan, violet, pink.
public enum Scorpion {
    public static let glow = [Theme.Palette.canopyHi, Theme.Palette.canopy, Theme.Palette.canopyDeep]
    public static let ring = AngularGradient(colors: glow + [glow[0]], center: .center)
}
