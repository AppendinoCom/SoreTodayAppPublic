// Draws the Apple Watch app icon: a teal flame with a kettlebell, the
// phone's mark redrawn in the watch's colours. Drawn here, no artwork from
// elsewhere. Run from app/:
//   swift tool/watch/draw_icon.swift ios/SoreTodayWatch/Assets.xcassets/AppIcon.appiconset/AppIcon.png
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let background = CGColor(red: 0.04, green: 0.08, blue: 0.08, alpha: 1)
let tealLight = CGColor(red: 0x5F / 255, green: 0xB3 / 255, blue: 0xB3 / 255, alpha: 1)
let tealDark = CGColor(red: 0x2B / 255, green: 0x74 / 255, blue: 0x74 / 255, alpha: 1)

/// The flame, in a 1024 frame with y down.
func flame() -> CGPath {
  let p = CGMutablePath()
  p.move(to: CGPoint(x: 512, y: 880))
  p.addCurve(to: CGPoint(x: 272, y: 620), control1: CGPoint(x: 360, y: 880), control2: CGPoint(x: 262, y: 770))
  p.addCurve(to: CGPoint(x: 352, y: 390), control1: CGPoint(x: 280, y: 520), control2: CGPoint(x: 330, y: 450))
  p.addCurve(to: CGPoint(x: 420, y: 520), control1: CGPoint(x: 380, y: 450), control2: CGPoint(x: 400, y: 495))
  p.addCurve(to: CGPoint(x: 590, y: 140), control1: CGPoint(x: 410, y: 370), control2: CGPoint(x: 470, y: 250))
  p.addCurve(to: CGPoint(x: 650, y: 500), control1: CGPoint(x: 540, y: 290), control2: CGPoint(x: 570, y: 390))
  p.addCurve(to: CGPoint(x: 700, y: 400), control1: CGPoint(x: 670, y: 460), control2: CGPoint(x: 690, y: 430))
  p.addCurve(to: CGPoint(x: 752, y: 640), control1: CGPoint(x: 750, y: 480), control2: CGPoint(x: 770, y: 560))
  p.addCurve(to: CGPoint(x: 512, y: 880), control1: CGPoint(x: 735, y: 790), control2: CGPoint(x: 640, y: 880))
  p.closeSubpath()
  return p
}

/// The kettlebell grown by [grow] points on every side.
func kettlebell(grow g: CGFloat) -> CGPath {
  let p = CGMutablePath()
  // A wide body with a flat base, under a narrower handle.
  p.addRoundedRect(
    in: CGRect(x: 382 - g, y: 652 - g, width: 260 + 2 * g, height: 196 + 2 * g),
    cornerWidth: 118 + g, cornerHeight: 98 + g)
  p.addRoundedRect(
    in: CGRect(x: 442 - g, y: 566 - g, width: 140 + 2 * g, height: 130 + 2 * g),
    cornerWidth: 48 + g, cornerHeight: 48 + g)
  return p
}

func handleHole() -> CGPath {
  CGPath(
    roundedRect: CGRect(x: 476, y: 600, width: 72, height: 46),
    cornerWidth: 23, cornerHeight: 23, transform: nil)
}

let context = CGContext(
  data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
  space: CGColorSpace(name: CGColorSpace.sRGB)!,
  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
// y down, like the coordinates above.
context.translateBy(x: 0, y: CGFloat(size))
context.scaleBy(x: 1, y: -1)

context.setFillColor(background)
context.fill(CGRect(x: 0, y: 0, width: size, height: size))

let gradient = CGGradient(
  colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [tealLight, tealDark] as CFArray,
  locations: [0, 1])!
func fillTeal(_ path: CGPath) {
  context.saveGState()
  context.addPath(path)
  context.clip()
  context.drawLinearGradient(
    gradient, start: CGPoint(x: 512, y: 140), end: CGPoint(x: 512, y: 880), options: [])
  context.restoreGState()
}

fillTeal(flame())
context.setFillColor(background)
context.addPath(kettlebell(grow: 22))
context.fillPath()
fillTeal(kettlebell(grow: 0))
context.setFillColor(background)
context.addPath(handleHole())
context.fillPath()

let url = URL(fileURLWithPath: CommandLine.arguments[1])
let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(destination, context.makeImage()!, nil)
precondition(CGImageDestinationFinalize(destination), "could not write \(url.path)")
