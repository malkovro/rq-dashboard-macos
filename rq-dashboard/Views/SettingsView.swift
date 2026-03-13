import SwiftUI

struct SettingsView: View {
    @ObservedObject var service: RQDashboardService
    @Binding var isPresented: Bool
    @State private var baseURL = "https://claim-automation-iso-1be55f5ec95e.herokuapp.com/rq/dashboard/"
    @State private var pollInterval = 2.0
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var testResult: String?
    
    var body: some View {
        VStack(spacing: 20) {
            Text("RQ Dashboard Settings")
                .font(.headline)
            
            Form {
                Section("Connection") {
                    LabeledContent("Base URL") {
                        TextField("https://claim-automation-iso-1be55f5ec95e.herokuapp.com/rq/dashboard/", text: $baseURL)
                            .textFieldStyle(.roundedBorder)
                    }
                    LabeledContent("Username") {
                        TextField("username", text: $username)
                            .textFieldStyle(.roundedBorder)
                            .autocorrectionDisabled(true)
                    }
                    LabeledContent("Password") {
                        SecureField("password", text: $password)
                            .textFieldStyle(.roundedBorder)
                    }
                    
                    Button("Test Connection") {
                        testConnection()
                    }
                    .buttonStyle(.bordered)
                    
                    if let result = testResult {
                        Text(result)
                            .font(.caption)
                            .foregroundColor(result.contains("Success") ? .green : .red)
                    }
                }
                
                Section("Polling") {
                    LabeledContent("Refresh Interval (seconds)") {
                        Slider(value: $pollInterval, in: 1...10, step: 0.5)
                        Text(String(format: "%.1f", pollInterval))
                            .frame(width: 50)
                    }
                }
            }
            .padding()
            
            Divider()
            
            HStack {
                Button("Cancel") {
                    isPresented = false
                }
                .buttonStyle(.bordered)
                
                Spacer()
                
                Button("Save") {
                    saveSettings()
                    isPresented = false
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .frame(width: 400)
        .onAppear {
            baseURL = service.baseURL.absoluteString
            username = service.credentials.user ?? "rq_admin"
            password = service.credentials.password ?? "rq_pass"
            
        }
    }
    
    private func testConnection() {
        // Normalize base URL to ensure trailing slash is removed for path appending
        let trimmedBase = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var components = URLComponents(string: trimmedBase) else {
            testResult = "Invalid URL"
            return
        }
        // rq-dashboard JSON endpoint lives at /<int:instance_number>/data/queues.json; default to instance 0
        var path = components.path
        if path.hasSuffix("/") { path.removeLast() }
        path += "/0/data/queues.json"
        components.path = path
        guard let testURL = components.url else {
            testResult = "Invalid URL"
            return
        }

        var request = URLRequest(url: testURL)
        if !username.isEmpty {
            let authString = "\(username):\(password)"
            if let authData = authString.data(using: .utf8) {
                let token = authData.base64EncodedString()
                request.setValue("Basic \(token)", forHTTPHeaderField: "Authorization")
            }
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    testResult = "Failed: \(error.localizedDescription)"
                } else if let httpResponse = response as? HTTPURLResponse {
                    if (200...299).contains(httpResponse.statusCode) {
                        testResult = "Success! Connected to RQ Dashboard"
                    } else {
                        let body = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
                        testResult = "Failed: HTTP \(httpResponse.statusCode) \(body)"
                    }
                } else {
                    testResult = "Failed: Invalid response"
                }
            }
        }.resume()
    }
    
    private func saveSettings() {
        // Update the existing service in-place when possible
        service.updateBaseURL(baseURL)
        service.updateCredentials(username: username, password: password)
        service.startPolling(interval: pollInterval)
    }
}

#Preview {
    @Previewable @State var isPresented = true
    SettingsView(service: RQDashboardService(), isPresented: $isPresented)
}
// MARK: - Backwards-compatible hooks if service doesn't expose mutating APIs
extension RQDashboardService {
    @discardableResult func updateBaseURL(_ newBase: String) -> Self {
        if let url = URL(string: newBase) {
            #if compiler(>=5.9)
            self.baseURL = url
            #endif
        }
        return self
    }
    @discardableResult func updateCredentials(username: String, password: String) -> Self {
        #if compiler(>=5.9)
        self.credentials = URLCredential(user: username, password: password, persistence: .permanent)
        #endif
        return self
    }
}

