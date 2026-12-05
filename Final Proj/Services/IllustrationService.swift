import ImagePlayground
import CoreImage

enum IllustrationService {
    static func illustrate(prompt: String, style: ImagePlaygroundStyle = .illustration) async throws -> Data {
        let imageCreator = try await ImageCreator()
        let concepts: [ImagePlaygroundConcept] = [.text(prompt)]
        let images = imageCreator.images(for: concepts, style: style, limit: 1)

        for try await image in images {
            let context = CIContext()
            let ciImage = CIImage(cgImage: image.cgImage)
            guard let pngData = context.pngRepresentation(
                of: ciImage,
                format: .RGBA8,
                colorSpace: ciImage.colorSpace ?? CGColorSpaceCreateDeviceRGB()
            ) else {
                throw IllustrationError.encodingFailed
            }
            return pngData
        }

        throw IllustrationError.noImageProduced
    }

    enum IllustrationError: LocalizedError {
        case noImageProduced
        case encodingFailed
        var errorDescription: String? {
            switch self {
            case .noImageProduced: "Couldn't generate an illustration for this chapter."
            case .encodingFailed: "Couldn't encode the generated illustration."
            }
        }
    }
}
