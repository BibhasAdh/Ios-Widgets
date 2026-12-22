import UIKit

/// Downscaled photos kept in the App Group container so widgets can read them.
final class PhotoStore {
    static let shared = PhotoStore()

    private let directory: URL
    private static let themePrefix = "theme-"

    init(directory: URL = AppGroup.containerURL.appendingPathComponent("Photos", isDirectory: true)) {
        self.directory = directory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    /// Photos for the photo frame widget, oldest first (theme backgrounds excluded).
    func photoFiles() -> [String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        return names
            .filter { $0.hasSuffix(".jpg") && !$0.hasPrefix(Self.themePrefix) }
            .sorted()
    }

    func url(for name: String) -> URL {
        directory.appendingPathComponent(name)
    }

    func image(named name: String) -> UIImage? {
        UIImage(contentsOfFile: url(for: name).path)
    }

    /// Saves image data as a downscaled JPEG and returns its file name.
    @discardableResult
    func add(imageData: Data, maxDimension: CGFloat = 1000, isThemeBackground: Bool = false) -> String? {
        guard let image = UIImage(data: imageData) else { return nil }
        let scaled = image.downscaled(maxDimension: maxDimension)
        guard let jpeg = scaled.jpegData(compressionQuality: 0.85) else { return nil }
        let stamp = String(format: "%013.0f", Date().timeIntervalSince1970 * 1000)
        let prefix = isThemeBackground ? "theme" : "photo"
        let name = "\(prefix)-\(stamp)-\(UUID().uuidString.prefix(6)).jpg"
        do {
            try jpeg.write(to: url(for: name), options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    func delete(named name: String) {
        try? FileManager.default.removeItem(at: url(for: name))
    }
}

extension UIImage {
    func downscaled(maxDimension: CGFloat) -> UIImage {
        let longest = max(size.width, size.height)
        guard longest > maxDimension, longest > 0 else { return self }
        let scale = maxDimension / longest
        let newSize = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
