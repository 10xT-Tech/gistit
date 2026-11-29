// A photo-like French shop notice for the "Get it → photo" App Store screenshot.
// swift tools/appstore/notice.swift <out.jpg>
import AppKit

let out = CommandLine.arguments[1]
let W: CGFloat = 1500, H: CGFloat = 2000
let image = NSImage(size: NSSize(width: W, height: H))
image.lockFocus()
let ctx = NSGraphicsContext.current!.cgContext

// Shop door: dark red frame around grey glass, a soft vertical light.
NSColor(calibratedRed: 0.55, green: 0.13, blue: 0.14, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: W, height: H).fill()
let glass = NSRect(x: 120, y: 0, width: W - 240, height: H)
NSGradient(colors: [NSColor(white: 0.22, alpha: 1), NSColor(white: 0.36, alpha: 1), NSColor(white: 0.24, alpha: 1)])!
    .draw(in: glass, angle: 0)

// The paper, a little rotated, with a shadow.
ctx.saveGState()
ctx.translateBy(x: W / 2, y: H / 2)
ctx.rotate(by: -0.025)
let paper = NSRect(x: -560, y: -760, width: 1120, height: 1480)
let shadow = NSShadow()
shadow.shadowBlurRadius = 40
shadow.shadowOffset = NSSize(width: 14, height: -20)
shadow.shadowColor = NSColor(white: 0, alpha: 0.55)
shadow.set()
NSColor(calibratedRed: 0.97, green: 0.95, blue: 0.90, alpha: 1).setFill()
NSBezierPath(rect: paper).fill()
NSShadow().set()
// Tape strips.
NSColor(white: 1, alpha: 0.55).setFill()
NSBezierPath(rect: NSRect(x: -470, y: 690, width: 220, height: 70)).fill()
NSBezierPath(rect: NSRect(x: 250, y: 690, width: 220, height: 70)).fill()

func line(_ text: String, y: CGFloat, size: CGFloat, weight: NSFont.Weight, italic: Bool = false) {
    var font = NSFont.systemFont(ofSize: size, weight: weight)
    if italic, let f = NSFont(descriptor: font.fontDescriptor.withSymbolicTraits(.italic), size: size) { font = f }
    let style = NSMutableParagraphStyle(); style.alignment = .center
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor(white: 0.12, alpha: 1), .paragraphStyle: style]
    NSAttributedString(string: text, attributes: attrs).draw(in: NSRect(x: -520, y: y, width: 1040, height: size * 1.5))
}
line("FERMETURE", y: 520, size: 96, weight: .heavy)
line("EXCEPTIONNELLE", y: 410, size: 96, weight: .heavy)
line("Chère clientèle,", y: 250, size: 52, weight: .regular)
line("le magasin sera fermé", y: 170, size: 52, weight: .regular)
line("le lundi 3 novembre", y: 90, size: 56, weight: .bold)
line("pour inventaire.", y: 10, size: 56, weight: .bold)
line("Réouverture mardi à 9 h 30.", y: -150, size: 50, weight: .regular)
line("Merci de votre compréhension.", y: -230, size: 50, weight: .regular)
line("— La Direction", y: -450, size: 50, weight: .medium, italic: true)
ctx.restoreGState()

image.unlockFocus()
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9])!.write(to: URL(fileURLWithPath: out))
