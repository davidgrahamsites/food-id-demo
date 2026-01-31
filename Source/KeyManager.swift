
import SwiftUI

class KeyManager: ObservableObject {
    static let shared = KeyManager()
    
    enum AIProvider: String, CaseIterable, Identifiable {
        case alibaba = "Alibaba (Qwen)"
        case grok = "xAI (Grok)"
        
        var id: String { self.rawValue }
    }
    
    @AppStorage("dashscope_api_key") var apiKey: String = ""
    @AppStorage("grok_api_key") var grokApiKey: String = ""
    @AppStorage("selected_ai_provider") var selectedProvider: AIProvider = .alibaba
    @AppStorage("is_hot_dog_mode") var isHotDogMode: Bool = false
    
    private init() {}
    
    var hasKey: Bool {
        switch selectedProvider {
        case .alibaba:
            return !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .grok:
            return !grokApiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    var currentKey: String {
        switch selectedProvider {
        case .alibaba: return apiKey
        case .grok: return grokApiKey
        }
    }
}
