import AppKit
import Foundation
import ImageIO

// Render the app's frame glyph at the single-size iOS asset resolution.
let folder = URL(fileURLWithPath: "App/Assets.xcassets", isDirectory: true)
let icons = folder.appendingPathComponent("AppIcon.appiconset")
try FileManager.default.createDirectory(at: icons, withIntermediateDirectories: true)
enum IconError: Error { case drawingSurface, pngEncoding }
guard let surface = CGContext(data: nil, width: 1024, height: 1024,
    bitsPerComponent: 8, bytesPerRow: 4096, space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
    throw IconError.drawingSurface
}
NSGraphicsContext.current = NSGraphicsContext(cgContext: surface, flipped: false)
let background = NSGradient(starting: NSColor(red: 0.02, green: 0.10, blue: 0.16, alpha: 1),
                            ending: NSColor(red: 0.04, green: 0.36, blue: 0.36, alpha: 1))!
background.draw(in: NSRect(x: 0,y: 0,width: 1024,height: 1024), angle: 55)
NSColor(red: 0.55, green: 1, blue: 0.88, alpha: 1).set()
let frame = NSBezierPath(roundedRect: NSRect(x: 217,y: 217,width: 590,height: 590), xRadius: 188,yRadius: 188)
frame.lineWidth = 68
frame.stroke()
let tail = NSBezierPath()
tail.move(to: NSPoint(x: 595,y: 429))
tail.line(to: NSPoint(x: 818,y: 206))
tail.lineWidth = 68
tail.lineCapStyle = .round
tail.stroke()
NSColor.white.setFill()
NSBezierPath(ovalIn: NSRect(x: 394,y: 494,width: 136,height: 136)).fill()
NSGraphicsContext.current = nil
let url = icons.appendingPathComponent("Icon.png")
guard let image = surface.makeImage(),
      let output = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)
else { throw IconError.pngEncoding }
CGImageDestinationAddImage(output, image, nil)
guard CGImageDestinationFinalize(output) else { throw IconError.pngEncoding }
try """
{"info":{"author":"xcode","version":1}}
""".write(to: folder.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
try """
{"images":[{"filename":"Icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}
""".write(to: icons.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
