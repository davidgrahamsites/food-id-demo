
import SwiftUI

// Robust state management for sheets
enum ActiveSheet: Identifiable {
    case camera
    case photoLibrary
    case settings
    
    var id: Int {
        hashValue
    }
}

struct ContentView: View {
    @StateObject private var keyManager = KeyManager.shared
    @State private var image: UIImage?
    
    // Single source of truth for the active sheet
    @State private var activeSheet: ActiveSheet?
    
    @State private var isAnalyzing = false
    @State private var analysisResult: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header / API Key Status
                HStack {
                    if keyManager.hasKey {
                        Label("API Key Set", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                    } else {
                        Label("No API Key", systemImage: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                    Spacer()
                    Button(action: { activeSheet = .settings }) {
                        Image(systemName: "gear")
                            .font(.title2)
                    }
                }
                .padding()
                
                // Image Preview Area
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(UIColor.secondarySystemBackground))
                        .shadow(radius: 2)
                    
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(12)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "photo.on.rectangle")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("No Image Selected")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .frame(maxHeight: 300)
                .padding(.horizontal)
                
                // MAIN ACTION BUTTONS
                HStack(spacing: 15) {
                    // 1. Camera Button
                    Button(action: {
                        activeSheet = .camera
                    }) {
                        VStack {
                            Image(systemName: "camera.fill")
                                .font(.title2)
                            Text("Camera")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    // 2. Library Button
                    Button(action: {
                        activeSheet = .photoLibrary
                    }) {
                        VStack {
                            Image(systemName: "photo.fill")
                                .font(.title2)
                            Text("Library")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    // 3. Identify Button
                    Button(action: analyzeImage) {
                        VStack {
                            if isAnalyzing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "magnifyingglass")
                                    .font(.title2)
                            }
                            Text(isAnalyzing ? "..." : "Identify")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(canAnalyze ? Color.indigo : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    .disabled(!canAnalyze)
                }
                .padding(.horizontal)
                
                // Result ScrollView
                VStack(alignment: .leading) {
                    Text("Result:")
                        .font(.headline)
                        .padding(.top)
                    
                    ScrollView {
                        Text(analysisResult ?? "Take a photo or pick one to Identify.")
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(8)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Food ID")
            .sheet(item: $activeSheet) { item in
                switch item {
                case .camera:
                    CameraView(image: $image)
                        .ignoresSafeArea()
                case .photoLibrary:
                    PhotoPicker(image: $image)
                        .ignoresSafeArea()
                case .settings:
                    SettingsView()
                }
            }
        }
    }
    
    var canAnalyze: Bool {
        return image != nil && !isAnalyzing && keyManager.hasKey
    }
    
    private func analyzeImage() {
        guard let image = image else { return }
        
        isAnalyzing = true
        analysisResult = nil
        
        Task {
            do {
                let result = try await APIService.shared.analyzeImage(image, apiKey: keyManager.currentKey, provider: keyManager.selectedProvider, hotDogMode: keyManager.isHotDogMode)
                DispatchQueue.main.async {
                    self.analysisResult = result
                    self.isAnalyzing = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.analysisResult = "Error: \(error.localizedDescription)"
                    self.isAnalyzing = false
                }
            }
        }
    }
}

struct SettingsView: View {
    @ObservedObject var keyManager = KeyManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            Form {
                // Provider Selection
                Section(header: Text("AI Provider")) {
                    Picker("Provider", selection: $keyManager.selectedProvider) {
                        ForEach(KeyManager.AIProvider.allCases) { provider in
                            Text(provider.rawValue).tag(provider)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                // Dynamic Settings based on Provider
                if keyManager.selectedProvider == .alibaba {
                    Section(header: Text("Alibaba (Qwen)")) {
                        TextField("sk-...", text: $keyManager.apiKey)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        
                        TextField("Model Name (e.g. qwen-vl-max)", text: Binding(
                            get: { UserDefaults.standard.string(forKey: "dashscope_model_name") ?? "qwen-vl-max" },
                            set: { UserDefaults.standard.set($0, forKey: "dashscope_model_name") }
                        ))
                        .autocapitalization(.none)
                    }
                } else {
                    Section(header: Text("xAI (Grok)")) {
                        TextField("xai-...", text: $keyManager.grokApiKey)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                        
                        TextField("Model Name (e.g. grok-4-1-fast-reasoning)", text: Binding(
                            get: { UserDefaults.standard.string(forKey: "grok_model_name") ?? "grok-4-1-fast-reasoning" },
                            set: { UserDefaults.standard.set($0, forKey: "grok_model_name") }
                        ))
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        
                        Text("Default is 'grok-4-1-fast-reasoning'.")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Section(header: Text("Special Modes")) {
                    Toggle("Hot Dog Mode", isOn: $keyManager.isHotDogMode)
                        .tint(.red)
                    if keyManager.isHotDogMode {
                        Text("App will only identify if it's a Hot Dog or not.")
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                Section {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
