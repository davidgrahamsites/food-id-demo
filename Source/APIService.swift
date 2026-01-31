
import Foundation
import UIKit

class APIService {
    static let shared = APIService()
    
    private init() {}
    
    enum APIError: LocalizedError {
        case invalidURL
        case invalidImage
        case missingAPIKey
        case decodingError
        case serverError(String)
        case unknown(String)
        
        var errorDescription: String? {
            switch self {
            case .invalidURL: return "The API URL is invalid."
            case .invalidImage: return "Could not process the image."
            case .missingAPIKey: return "API Key is missing. Please check settings."
            case .decodingError: return "Failed to decode the response from the server."
            case .serverError(let msg): return "Server Error: \(msg)"
            case .unknown(let msg): return "Unknown Error: \(msg)"
            }
        }
    }
    
    func analyzeImage(_ image: UIImage, apiKey: String, provider: KeyManager.AIProvider, hotDogMode: Bool) async throws -> String {
        guard !apiKey.isEmpty else {
            throw APIError.missingAPIKey
        }
        
        // 1. Prepare Image
        guard let base64Image = ImageUtils.prepareForUpload(image) else {
            throw APIError.invalidImage
        }
        
        // Prepare Prompt
        let prompt = hotDogMode 
            ? "Is this a Hot Dog? Answer ONLY with 'Hot Dog' or 'Not Hot Dog'."
            : "Identify the food in this image. Return the food name and a short description. Keep it brief."
        
        // 2. URL Request & Payload
        let url: URL
        var request: URLRequest
        
        switch provider {
        case .alibaba:
            let urlString = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions"
            guard let validUrl = URL(string: urlString) else { throw APIError.invalidURL }
            url = validUrl
            
            let modelName = UserDefaults.standard.string(forKey: "dashscope_model_name") ?? "qwen-vl-max"
            let jsonPayload: [String: Any] = [
                "model": modelName,
                "messages": [
                    [
                        "role": "user",
                        "content": [
                            ["type": "text", "text": prompt],
                            ["type": "image_url", "image_url": ["url": base64Image]]
                        ]
                    ]
                ]
            ]
            
            request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: jsonPayload)
            
        case .grok:
            let urlString = "https://api.x.ai/v1/chat/completions"
            guard let validUrl = URL(string: urlString) else { throw APIError.invalidURL }
            url = validUrl
            
            let modelName = UserDefaults.standard.string(forKey: "grok_model_name") ?? "grok-4-1-fast-reasoning"
            
            let jsonPayload: [String: Any] = [
                "model": modelName,
                "messages": [
                    [
                        "role": "user",
                        "content": [
                            ["type": "text", "text": prompt],
                            ["type": "image_url", "image_url": ["url": base64Image, "detail": "high"]]
                        ]
                    ]
                ],
                "stream": false,
                "temperature": 0
            ]
            
            request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: jsonPayload)
        }
        
        // 3. Send Request
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            let errorMsg = String(data: data, encoding: .utf8) ?? "Unknown Error"
            throw APIError.serverError("Status \(httpResponse.statusCode): \(errorMsg)")
        }
        
        // 4. Decode Response
        if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
           let choices = json["choices"] as? [[String: Any]],
           let firstChoice = choices.first,
           let message = firstChoice["message"] as? [String: Any],
           let content = message["content"] as? String {
            return content
        }
        
        throw APIError.decodingError
    }
}
