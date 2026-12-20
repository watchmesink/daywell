// Run from the project root on macOS with Swift. The input PNGs are full,
// unretouched Daywell store-preview captures, with sample Screen Time data.
import AppKit
import UniformTypeIdentifiers

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let inputs = root.appendingPathComponent("build/store-captures")
// Keep the verified 1.1.4 submission and its checksums intact.
let output = root.appendingPathComponent("publishing/next-update/screenshots")
let rgb = CGColorSpace(name: CGColorSpace.sRGB)!
let sizes = [("6.3-inch", 1206, 2622), ("6.9-inch", 1320, 2868)]

struct Slide {
    let name, source, headline, accent, detail: String
    let sky: [Int]
    let highlight: Int
    var dark: Bool { source.hasSuffix("dark") }
}
let slides = [
    Slide(name: "01-bedtime", source: "dashboard-dark",
          headline: "Stop scrolling", accent: "at bedtime.",
          detail: "Block apps on a schedule.\nNo skip button.",
          sky: [0x17142e, 0x332045, 0xc06365, 0x462947, 0x151326], highlight: 0xffc28c),
    Slide(name: "02-shared-limit", source: "setup-light",
          headline: "One app", accent: "or several.",
          detail: "Set your own daily limit.\nSwitching apps won’t reset it.",
          sky: [0xfff1dc, 0xffe6c6, 0xffb58f, 0xf1b0a7, 0xd89590], highlight: 0x99392a),
    Slide(name: "03-what-to-block", source: "apps-light",
          headline: "Block apps", accent: "and websites.",
          detail: "Pick just one or a whole category,\nlike Social or Games.",
          sky: [0xf6efff, 0xe7dffa, 0xffceb7, 0xc1b5df, 0x9592c3], highlight: 0x60398e),
    Slide(name: "04-screen-time", source: "dashboard-light",
          headline: "See today’s", accent: "screen time.",
          detail: "Compare your total with your\n7-day average.",
          sky: [0xfff4e3, 0xffe7d0, 0xffc498, 0xe2b4b1, 0xb9a6c4], highlight: 0x963c2b),
    Slide(name: "05-privacy", source: "rules-dark",
          headline: "No account.", accent: "No tracking.",
          detail: "Daywell stores your rules\non your iPhone.",
          sky: [0x17142e, 0x312554, 0x9076af, 0x583f71, 0x1e1837], highlight: 0xf7c09f)
]

func color(_ hex: Int, alpha: CGFloat = 1) -> CGColor {
    let components = [16,8,0].map { CGFloat((hex >> $0) & 255) / 255 }
    return CGColor(colorSpace: rgb, components: components + [alpha])!
}

func bitmap(_ width: Int, _ height: Int) -> CGContext {
    let canvas = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                           bytesPerRow: 0, space: rgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    canvas.interpolationQuality = .high
    return canvas
}

func save(_ image: CGImage, to url: URL) throws {
    try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    let buffer = NSMutableData()
    let destination = CGImageDestinationCreateWithData(buffer, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    precondition(CGImageDestinationFinalize(destination))
    try (buffer as Data).write(to: url, options: .atomic)
}

func capture(_ url: URL) throws -> CGImage {
    let data = try Data(contentsOf: url)
    guard let src = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(src, 0, nil), image.width == 1206, image.height == 2622
    else { fatalError("Expected a 1206 × 2622 store preview at \(url.path)") }
    return image
}

let italic = CTFontManagerCreateFontDescriptorsFromURL(
    URL(fileURLWithPath: "/System/Library/Fonts/NewYorkItalic.ttf") as CFURL
) as! [CTFontDescriptor]

func setLine(_ text: String, on canvas: CGContext, baseline: CGFloat, size: CGFloat,
             ink: Int, emphasis: Bool = false, body: Bool = false) {
    let font: CTFont
    if emphasis {
        let axes: [Int: CGFloat] = [0x77676874: 620, 0x6f70737a: 72]
        let desc = CTFontDescriptorCreateCopyWithAttributes(italic[0], [kCTFontVariationAttribute: axes] as CFDictionary)
        font = CTFontCreateWithFontDescriptor(desc, size, nil)
    } else {
        font = NSFont.systemFont(ofSize: size, weight: body ? .medium : .bold)
    }
    let string = NSAttributedString(string: text, attributes: [
        .font: font, .foregroundColor: NSColor(cgColor: color(ink))!,
        .kern: -size * (body ? 0.006 : emphasis ? 0.022 : 0.03)
    ])
    let line = CTLineCreateWithAttributedString(string)
    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    precondition(bounds.width < 1086, "Line too wide: \(text), \(bounds.width)")
    canvas.textPosition = CGPoint(x: 603 - bounds.midX, y: 2622 - baseline)
    CTLineDraw(line, canvas)
}

func compose(_ slide: Slide, _ screen: CGImage, width: Int, height: Int) -> CGImage {
    let c = bitmap(width, height)
    let scale = CGFloat(width) / 1206
    c.scaleBy(x: scale, y: scale)
    let gradient = CGGradient(colorsSpace: rgb, colors: slide.sky.map { color($0) } as CFArray,
                              locations: [0, 0.22, 0.43, 0.60, 1])!
    c.drawLinearGradient(gradient, start: CGPoint(x: 603, y: 2622), end: CGPoint(x: 603, y: 0),
                         options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    // A band of dots echoes the pixel grid in Daywell's ocean artwork.
    for y in stride(from: 530, to: 1800, by: 14) {
        let radius = 4.7 * pow(max(0, 1 - abs(CGFloat(y) - 1090) / 555), 1.6)
        c.setFillColor(color(slide.dark ? 0xffd5a5 : 0xffffff, alpha: 0.44))
        for x in stride(from: 8, to: 1206, by: 14) {
            c.fillEllipse(in: CGRect(x: CGFloat(x)-radius, y: 2622-CGFloat(y)-radius, width: 2*radius, height: 2*radius))
        }
    }

    setLine(slide.headline, on: c, baseline: 218, size: 157, ink: slide.dark ? 0xfffaf4 : 0x20182e)
    setLine(slide.accent, on: c, baseline: 382, size: 165, ink: slide.highlight, emphasis: true)
    for (index, line) in slide.detail.components(separatedBy: "\n").enumerated() {
        setLine(line, on: c, baseline: 498 + 66 * CGFloat(index), size: 56,
                ink: slide.dark ? 0xf5ebf5 : 0x393047, body: true)
    }

    // Keep the next block and the daily limit together. End each crop between
    // rows so the last line of visible text is always complete.
    let w: CGFloat
    let top: CGFloat
    switch slide.source {
    case "dashboard-dark": (w, top) = (988, 680)
    case "setup-light": (w, top) = (996, 715)
    case "dashboard-light": (w, top) = (1108, 810)
    case "apps-light", "apps-dark": (w, top) = (1042, 715)
    default: (w, top) = (944, 704)
    }
    let h = w * CGFloat(screen.height) / CGFloat(screen.width)
    let rect = CGRect(x: (1206-w)/2, y: 2622 - top - h, width: w, height: h)
    let radius = 185 * w / 1206
    func bezel(_ inset: CGFloat) -> CGPath {
        CGPath(roundedRect: rect.insetBy(dx: -inset, dy: -inset), cornerWidth: radius + inset,
               cornerHeight: radius + inset, transform: nil)
    }
    c.saveGState()
    c.setShadow(offset: CGSize(width: 0, height: -30 * scale), blur: 60 * scale, color: color(0x180d27, alpha: 0.45))
    c.addPath(bezel(28))
    c.setFillColor(color(0x221f28))
    c.fillPath()
    c.restoreGState()
    for (inset, ink) in [(26, 0xdfd5cc), (23, 0x59535a), (18, 0x09090c)] {
        c.addPath(bezel(CGFloat(inset)))
        c.setFillColor(color(ink))
        c.fillPath()
    }
    c.addPath(bezel(0))
    c.clip()
    c.draw(screen, in: rect)
    return c.makeImage()!
}

let sheet = bitmap(330 * slides.count + 20, 694)
sheet.setFillColor(color(0xffffff))
sheet.fill(CGRect(x: 0, y: 0, width: sheet.width, height: sheet.height))
let captures = try slides.map { try capture(inputs.appendingPathComponent($0.source + ".png")) }
for (index, slide) in slides.enumerated() {
    for (directory, width, height) in sizes {
        let image = compose(slide, captures[index], width: width, height: height)
        try save(image, to: output.appendingPathComponent("\(directory)/\(slide.name).png"))
        if width == 1206 {
            sheet.draw(image, in: CGRect(x: 20 + 330 * index, y: 10, width: 310, height: 674))
        }
    }
}
try save(sheet.makeImage()!, to: output.appendingPathComponent("contact-sheet.png"))
