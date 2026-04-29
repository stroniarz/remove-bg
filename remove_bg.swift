import Foundation
import Vision
import CoreImage
import AppKit

guard CommandLine.arguments.count >= 3 else {
    FileHandle.standardError.write("usage: remove_bg <input> <output.png>\n".data(using: .utf8)!)
    exit(1)
}

let inputPath = CommandLine.arguments[1]
let outputPath = CommandLine.arguments[2]

let inputURL = URL(fileURLWithPath: inputPath)
guard let nsImage = NSImage(contentsOf: inputURL),
      let tiff = nsImage.tiffRepresentation,
      let ciImage = CIImage(data: tiff) else {
    FileHandle.standardError.write("failed to load image: \(inputPath)\n".data(using: .utf8)!)
    exit(2)
}

let request = VNGenerateForegroundInstanceMaskRequest()
let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])

do {
    try handler.perform([request])
} catch {
    FileHandle.standardError.write("vision error: \(error)\n".data(using: .utf8)!)
    exit(3)
}

guard let observation = request.results?.first else {
    FileHandle.standardError.write("no foreground detected\n".data(using: .utf8)!)
    exit(4)
}

let maskedBuffer: CVPixelBuffer
do {
    maskedBuffer = try observation.generateMaskedImage(
        ofInstances: observation.allInstances,
        from: handler,
        croppedToInstancesExtent: false
    )
} catch {
    FileHandle.standardError.write("mask generation error: \(error)\n".data(using: .utf8)!)
    exit(5)
}

let maskedCI = CIImage(cvPixelBuffer: maskedBuffer)
let context = CIContext()
guard let cgImage = context.createCGImage(maskedCI, from: maskedCI.extent) else {
    FileHandle.standardError.write("cgimage conversion failed\n".data(using: .utf8)!)
    exit(6)
}

let rep = NSBitmapImageRep(cgImage: cgImage)
guard let pngData = rep.representation(using: .png, properties: [:]) else {
    FileHandle.standardError.write("png encoding failed\n".data(using: .utf8)!)
    exit(7)
}

let outputURL = URL(fileURLWithPath: outputPath)
try? FileManager.default.createDirectory(at: outputURL.deletingLastPathComponent(), withIntermediateDirectories: true)
try pngData.write(to: outputURL)
print("ok: \(outputPath)")
