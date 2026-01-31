
import UIKit

struct ImageUtils {
    /// Resizes and compresses the image for API upload.
    /// Max dimension 1024px, JPEG compression 0.7.
    static func prepareForUpload(_ image: UIImage) -> String? {
        // 1. Resize if needed
        let maxDimension: CGFloat = 1024
        var resizedImage = image
        
        let size = image.size
        if size.width > maxDimension || size.height > maxDimension {
            let ratio = min(maxDimension / size.width, maxDimension / size.height)
            let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)
            
            UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
            image.draw(in: CGRect(origin: .zero, size: newSize))
            resizedImage = UIGraphicsGetImageFromCurrentImageContext() ?? image
            UIGraphicsEndImageContext()
        }
        
        // 2. Convert to JPEG Data -> Base64
        guard let jpegData = resizedImage.jpegData(compressionQuality: 0.7) else {
            return nil
        }
        
        return "data:image/jpeg;base64,\(jpegData.base64EncodedString())"
    }
}
