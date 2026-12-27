//
//  Name:     icon.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Draws the app icon.
// Usage: swift scripts/icon.swift target.png

import AppKit

let size = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

/// A rectangle with rounded corners.
func rounded(_ rect: NSRect, _ radius: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
}
NSGradient(starting: NSColor(red: 0.05, green: 0.45, blue: 0.45, alpha: 1),
           ending: NSColor(red: 0.20, green: 0.75, blue: 0.60, alpha: 1))!
    .draw(in: rounded(NSRect(x: 100, y: 100, width: 824, height: 824), 185), angle: 90)
// Clock with a counterclockwise arrow: back in time
let center = NSPoint(x: 512, y: 530)
let radius: CGFloat = 245
NSColor.white.setStroke()
NSColor.white.setFill()

let ring = NSBezierPath()
ring.appendArc(withCenter: center, radius: radius, startAngle: 180, endAngle: 140, clockwise: false)
ring.lineWidth = 58
ring.lineCapStyle = .round
ring.stroke()

// Arrow head at the end of the arc (at 140 degrees, pointing down left)
let angle = 140 * CGFloat.pi / 180
let end = NSPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
let along = NSPoint(x: -sin(angle), y: cos(angle))
let across = NSPoint(x: cos(angle), y: sin(angle))
let head = NSBezierPath()
head.move(to: NSPoint(x: end.x + along.x * 115, y: end.y + along.y * 115))
head.line(to: NSPoint(x: end.x + across.x * 85, y: end.y + across.y * 85))
head.line(to: NSPoint(x: end.x - across.x * 85, y: end.y - across.y * 85))
head.close()
head.fill()

// Hands
let hands = NSBezierPath()
hands.move(to: NSPoint(x: 512, y: 675))
hands.line(to: center)
hands.line(to: NSPoint(x: 605, y: 475))
hands.lineWidth = 46
hands.lineCapStyle = .round
hands.lineJoinStyle = .round
hands.stroke()

// Circle with check mark
NSColor(red: 0.10, green: 0.30, blue: 0.35, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 590, y: 180, width: 290, height: 290)).fill()
let check = NSBezierPath()
check.move(to: NSPoint(x: 658, y: 328))
check.line(to: NSPoint(x: 716, y: 270))
check.line(to: NSPoint(x: 818, y: 383))
check.lineWidth = 42
check.lineCapStyle = .round
check.lineJoinStyle = .round
check.stroke()

try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
