// Frames a raw simulator screenshot for the App Store: a calm background, a headline (bold first line,
// regular second) and the screen in a phone that runs off the bottom edge.
// swift tools/appstore/frame.swift <shot.png> <out.png> <dark|light> "<Bold line>" "<Regular line>"
import AppKit

let args = CommandLine.arguments
let shot = NSImage(contentsOfFile: args[1])!
let out = args[2], dark = args[3] == "dark", title = args[4], subtitle = args[5]

let rep0 = shot.representations.first!
let W = CGFloat(rep0.pixelsWide), H = CGFloat(rep0.pixelsHigh)     // the store size = the simulator's
let canvas = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8,
                              samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                              bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: canvas)
let ctx = NSGraphicsContext.current!.cgContext

// Background: ink or paper, with a soft glow behind the phone.
let bg = dark ? NSColor(calibratedRed: 0.07, green: 0.07, blue: 0.08, alpha: 1)
              : NSColor(calibratedRed: 0.95, green: 0.94, blue: 0.92, alpha: 1)
bg.setFill(); NSRect(x: 0, y: 0, width: W, height: H).fill()
let glow = NSGradient(colors: [(dark ? NSColor(white: 1, alpha: 0.10) : NSColor(white: 1, alpha: 0.9)),
                               (dark ? NSColor(white: 1, alpha: 0) : NSColor(white: 1, alpha: 0))])!
glow.draw(fromCenter: NSPoint(x: W / 2, y: H * 0.42), radius: 0, toCenter: NSPoint(x: W / 2, y: H * 0.42),
          radius: W * 0.9, options: [])

// Headline, left-aligned like the store's best pages.
let ink = dark ? NSColor.white : NSColor(calibratedRed: 0.08, green: 0.08, blue: 0.09, alpha: 1)
let soft = dark ? NSColor(white: 1, alpha: 0.72) : NSColor(white: 0.08, alpha: 0.72)
let margin = W * 0.075, size = W * 0.066
let style = NSMutableParagraphStyle(); style.lineSpacing = size * 0.08
let text = NSMutableAttributedString(string: title + "\n", attributes: [
    .font: NSFont.systemFont(ofSize: size, weight: .bold), .foregroundColor: ink, .paragraphStyle: style])
text.append(NSAttributedString(string: subtitle, attributes: [
    .font: NSFont.systemFont(ofSize: size * 0.78, weight: .regular), .foregroundColor: soft, .paragraphStyle: style]))
let textTop = H * 0.955
let box = text.boundingRect(with: NSSize(width: W - margin * 2, height: H), options: [.usesLineFragmentOrigin])
text.draw(with: NSRect(x: margin, y: textTop - box.height, width: W - margin * 2, height: box.height),
          options: [.usesLineFragmentOrigin])

// The phone: 88% wide, top under the headline, running off the bottom.
let phoneW = W * 0.88, scale = phoneW / W
let bezel = phoneW * 0.032
let screenW = phoneW - bezel * 2, screenH = H * scale * (screenW / (W * scale))
let phoneH = screenH + bezel * 2
let phoneTop = textTop - box.height - H * 0.035
let phone = NSRect(x: (W - phoneW) / 2, y: phoneTop - phoneH, width: phoneW, height: phoneH)
let radius = phoneW * 0.15
let shadow = NSShadow()
shadow.shadowBlurRadius = W * 0.05; shadow.shadowOffset = NSSize(width: 0, height: -W * 0.015)
shadow.shadowColor = NSColor(white: 0, alpha: dark ? 0.6 : 0.28)
NSGraphicsContext.saveGraphicsState(); shadow.set()
NSColor(calibratedRed: 0.11, green: 0.11, blue: 0.12, alpha: 1).setFill()
NSBezierPath(roundedRect: phone, xRadius: radius, yRadius: radius).fill()
NSGraphicsContext.restoreGraphicsState()
// A thin metal edge.
NSColor(white: dark ? 0.45 : 0.62, alpha: 1).setStroke()
let edge = NSBezierPath(roundedRect: phone.insetBy(dx: bezel * 0.18, dy: bezel * 0.18),
                        xRadius: radius - bezel * 0.18, yRadius: radius - bezel * 0.18)
edge.lineWidth = bezel * 0.22; edge.stroke()
// The screen.
let screen = phone.insetBy(dx: bezel, dy: bezel)
let screenRadius = radius - bezel
NSGraphicsContext.saveGraphicsState()
NSBezierPath(roundedRect: screen, xRadius: screenRadius, yRadius: screenRadius).addClip()
shot.draw(in: screen, from: .zero, operation: .copy, fraction: 1)
NSGraphicsContext.restoreGraphicsState()
// The Dynamic Island.
let islandW = screenW * 0.29, islandH = screenW * 0.085
NSColor.black.setFill()
NSBezierPath(roundedRect: NSRect(x: W / 2 - islandW / 2, y: screen.maxY - screenW * 0.03 - islandH,
                                 width: islandW, height: islandH),
             xRadius: islandH / 2, yRadius: islandH / 2).fill()
_ = ctx

NSGraphicsContext.restoreGraphicsState()
// The store takes no transparency: redraw into an opaque RGB context and write that.
let opaque = CGContext(data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
                       space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
opaque.draw(canvas.cgImage!, in: CGRect(x: 0, y: 0, width: W, height: H))
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, "public.png" as CFString, 1, nil)!
CGImageDestinationAddImage(dest, opaque.makeImage()!, nil)
CGImageDestinationFinalize(dest)
