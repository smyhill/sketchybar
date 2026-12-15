// Small notification-style card for deploys, top right of the screen under the mouse. Clicks pass through.
//   confetti dev  "<title>" "<subtitle>"   blue card with a small pop of confetti
//   confetti prod "<title>" "<subtitle>"   orange card with a few small fireworks and a light confetti drift
// deploy.sh compiles it on first use: swiftc -O confetti.swift -o ~/Library/Caches/sketchybar/confetti
import Cocoa
import QuartzCore

let args = CommandLine.arguments
let prod = args.count > 1 && args[1] == "prod"
let title = args.count > 2 ? args[2] : (prod ? "Live on prod" : "Live on dev")
let subtitle = args.count > 3 ? args[3] : ""

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
  CGColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
          blue: CGFloat(hex & 0xff) / 255, alpha: alpha)
}

func shape(_ w: Int, _ h: Int, round: Bool) -> CGImage {
  let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  ctx.setFillColor(CGColor(gray: 1, alpha: 1))
  let rect = CGRect(x: 0, y: 0, width: w, height: h)
  if round { ctx.fillEllipse(in: rect) } else { ctx.fill(rect) }
  return ctx.makeImage()!
}

let strip = shape(6, 10, round: false)
let square = shape(7, 7, round: false)
let dot = shape(6, 6, round: true)
let spark = shape(4, 4, round: true)

let accent: UInt32 = prod ? 0xff9500 : 0x5ac8fa
let palette: [UInt32] = prod ? [0xff9500, 0xffd60a, 0xff6e6e, 0xffffff] : [0x5ac8fa, 0x0a84ff, 0x5af78e, 0xbf5af2]

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

let mouse = NSEvent.mouseLocation
let screen = NSScreen.screens.first { NSMouseInRect(mouse, $0.frame, false) } ?? NSScreen.main!
let visible = screen.visibleFrame
let panelSize = CGSize(width: 460, height: 240)
let panel = NSPanel(contentRect: CGRect(x: visible.maxX - panelSize.width - 4, y: visible.maxY - panelSize.height - 4,
                                        width: panelSize.width, height: panelSize.height),
                    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
panel.isOpaque = false
panel.backgroundColor = .clear
panel.hasShadow = false
panel.level = .screenSaver
panel.ignoresMouseEvents = true
panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
let view = NSView(frame: CGRect(origin: .zero, size: panelSize))
view.wantsLayer = true
panel.contentView = view
let root = view.layer!
let scale = screen.backingScaleFactor

// The card
let titleFont = NSFont.systemFont(ofSize: 14, weight: .semibold)
let subFont = NSFont.systemFont(ofSize: 12, weight: .regular)
let textWidth = max((title as NSString).size(withAttributes: [.font: titleFont]).width,
                    (subtitle as NSString).size(withAttributes: [.font: subFont]).width)
let cardW = min(max(textWidth + 76, 280), panelSize.width - 24)
let cardH: CGFloat = subtitle.isEmpty ? 48 : 62
let card = CALayer()
card.frame = CGRect(x: panelSize.width - cardW - 12, y: panelSize.height - cardH - 12, width: cardW, height: cardH)
card.backgroundColor = rgb(0x16153a, 0.96)
card.cornerRadius = 14
card.borderWidth = 1
card.borderColor = rgb(accent, 0.55)
card.shadowColor = CGColor(gray: 0, alpha: 1)
card.shadowOpacity = 0.35
card.shadowRadius = 10
card.shadowOffset = CGSize(width: 0, height: -3)

let badge = CALayer()
badge.frame = CGRect(x: 12, y: (cardH - 30) / 2, width: 30, height: 30)
badge.cornerRadius = 15
badge.backgroundColor = rgb(accent, 0.22)
card.addSublayer(badge)
let glyph = CATextLayer()
glyph.string = prod ? "🚀" : "✨"
glyph.fontSize = 15
glyph.alignmentMode = .center
glyph.contentsScale = scale
glyph.frame = CGRect(x: 0, y: 5, width: 30, height: 20)
badge.addSublayer(glyph)

func text(_ s: String, _ font: NSFont, _ color: CGColor, y: CGFloat) {
  let t = CATextLayer()
  t.string = s
  t.font = font
  t.fontSize = font.pointSize
  t.foregroundColor = color
  t.truncationMode = .end
  t.contentsScale = scale
  t.frame = CGRect(x: 52, y: y, width: cardW - 64, height: font.pointSize + 5)
  card.addSublayer(t)
}
if subtitle.isEmpty {
  text(title, titleFont, CGColor(gray: 1, alpha: 1), y: (cardH - 19) / 2)
} else {
  text(title, titleFont, CGColor(gray: 1, alpha: 1), y: cardH / 2 + 1)
  text(subtitle, subFont, rgb(0xdcd6f5, 0.85), y: cardH / 2 - 18)
}
root.addSublayer(card)

let hold = 4.2
let slide = CAKeyframeAnimation(keyPath: "position.x")
let restX = card.position.x
slide.values = [restX + 40, restX, restX, restX + 20]
slide.keyTimes = [0, 0.07, 0.9, 1]
slide.duration = hold
slide.timingFunctions = [CAMediaTimingFunction(name: .easeOut), CAMediaTimingFunction(name: .linear),
                         CAMediaTimingFunction(name: .easeIn)]
let fade = CAKeyframeAnimation(keyPath: "opacity")
fade.values = [0, 1, 1, 0]
fade.keyTimes = [0, 0.07, 0.9, 1]
fade.duration = hold
CATransaction.begin()
CATransaction.setDisableActions(true)
card.opacity = 0
CATransaction.commit()
card.add(slide, forKey: "slide")
card.add(fade, forKey: "fade")

// Particles, kept small and brief
func emit(at p: CGPoint, cells: [CAEmitterCell], angle: CGFloat, spread: CGFloat, for seconds: Double,
          shape: CAEmitterLayerEmitterShape = .point, width: CGFloat = 1) {
  let e = CAEmitterLayer()
  e.frame = root.bounds
  e.emitterPosition = p
  e.emitterShape = shape
  e.emitterSize = CGSize(width: width, height: 1)
  for cell in cells { cell.emissionLongitude = angle; cell.emissionRange = spread }
  e.emitterCells = cells
  e.beginTime = CACurrentMediaTime()
  root.insertSublayer(e, below: card)
  DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { e.birthRate = 0 }
}

func confetti(birth: Float, velocity: CGFloat, life: Float) -> [CAEmitterCell] {
  palette.enumerated().map { i, c in
    let cell = CAEmitterCell()
    cell.contents = [strip, square, dot][i % 3]
    cell.color = rgb(c)
    cell.birthRate = birth
    cell.lifetime = life
    cell.velocity = velocity
    cell.velocityRange = velocity * 0.4
    cell.yAcceleration = -260
    cell.spin = 2
    cell.spinRange = 6
    cell.scale = 0.8
    cell.scaleRange = 0.3
    cell.alphaSpeed = -0.5
    return cell
  }
}

func sparkle(at p: CGPoint) {
  let cells = palette.prefix(3).map { c -> CAEmitterCell in
    let cell = CAEmitterCell()
    cell.contents = spark
    cell.color = rgb(c)
    cell.birthRate = 90
    cell.lifetime = 0.9
    cell.velocity = 70
    cell.velocityRange = 20
    cell.yAcceleration = -60
    cell.scaleSpeed = -0.6
    cell.alphaSpeed = -0.9
    return cell
  }
  emit(at: p, cells: cells, angle: 0, spread: .pi * 2, for: 0.07)
}

panel.orderFrontRegardless()
let c = card.frame
DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
  if prod {
    sparkle(at: CGPoint(x: c.minX + 30, y: c.midY))
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { sparkle(at: CGPoint(x: c.midX, y: c.minY - 30)) }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { sparkle(at: CGPoint(x: c.maxX - 40, y: c.minY - 10)) }
    emit(at: CGPoint(x: c.midX, y: c.minY), cells: confetti(birth: 7, velocity: 60, life: 2.2),
         angle: -.pi / 2, spread: .pi / 3, for: 1.2, shape: .line, width: c.width - 40)
  } else {
    emit(at: CGPoint(x: c.minX + 27, y: c.midY), cells: confetti(birth: 45, velocity: 200, life: 1.8),
         angle: .pi * 0.85, spread: .pi / 4, for: 0.15)
  }
}

DispatchQueue.main.asyncAfter(deadline: .now() + hold + 0.2) { app.terminate(nil) }
app.run()
