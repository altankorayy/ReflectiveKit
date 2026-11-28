//
//  ShapesEdgesOutline.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct ShapesEdgesOutline: InsettableShape {

    var cornerRadius: CGFloat
    var notchRadius: CGFloat
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let frame = rect.insetBy(dx: insetAmount, dy: insetAmount)
        guard frame.width > 0, frame.height > 0 else { return Path() }
        let corner = max(0, min(cornerRadius - insetAmount, min(frame.width, frame.height) / 2))
        guard notchRadius > 0 else {
            return RoundedRectangle(cornerRadius: corner, style: .continuous).path(in: frame)
        }
        let notch = min(notchRadius + insetAmount, max(0, frame.height / 2 - corner))
        let rise = sqrt(max(notch * notch - insetAmount * insetAmount, 0))
        let trailingTop = Angle(radians: atan2(-rise, -insetAmount))
        let trailingBottom = Angle(radians: atan2(rise, -insetAmount))
        let leadingBottom = Angle(radians: atan2(rise, insetAmount))
        let leadingTop = Angle(radians: atan2(-rise, insetAmount))

        var path = Path()
        path.move(to: CGPoint(x: frame.minX + corner, y: frame.minY))
        path.addLine(to: CGPoint(x: frame.maxX - corner, y: frame.minY))
        path.addArc(
            center: CGPoint(x: frame.maxX - corner, y: frame.minY + corner),
            radius: corner, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false
        )
        path.addArc(
            center: CGPoint(x: rect.maxX, y: frame.midY),
            radius: notch, startAngle: trailingTop, endAngle: trailingBottom, clockwise: true
        )
        path.addArc(
            center: CGPoint(x: frame.maxX - corner, y: frame.maxY - corner),
            radius: corner, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false
        )
        path.addLine(to: CGPoint(x: frame.minX + corner, y: frame.maxY))
        path.addArc(
            center: CGPoint(x: frame.minX + corner, y: frame.maxY - corner),
            radius: corner, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false
        )
        path.addArc(
            center: CGPoint(x: rect.minX, y: frame.midY),
            radius: notch, startAngle: leadingBottom, endAngle: leadingTop, clockwise: true
        )
        path.addArc(
            center: CGPoint(x: frame.minX + corner, y: frame.minY + corner),
            radius: corner, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false
        )
        path.closeSubpath()
        return path
    }

    func inset(by amount: CGFloat) -> ShapesEdgesOutline {
        var outline = self
        outline.insetAmount += amount
        return outline
    }
}
