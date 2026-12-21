import AppKit
import Foundation

// Render the app's frame glyph at the single-size iOS asset resolution.
let folder = URL(fileURLWithPath: "App/Assets.xcassets", isDirectory: true)
let icons = folder.appendingPathComponent("AppIcon.appiconset")
try FileManager.default.createDirectory(at: icons, withIntermediateDirectories: true)
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024,
    bitsPerSample: 8, samplesPerPixel: 3, hasAlpha: false, isPlanar: false,
    colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
let context = NSGraphicsContext(bitmapImageRep: bitmap)!
NSGraphicsContext.current = context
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
context.flushGraphics()
try bitmap.representation(using: .png, properties: [:])!.write(to: icons.appendingPathComponent("Icon.png"))
try """
{"info":{"author":"xcode","version":1}}
""".write(to: folder.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
try """
{"images":[{"filename":"Icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}
""".write(to: icons.appendingPathComponent("Contents.json"), atomically: true, encoding: .utf8)
