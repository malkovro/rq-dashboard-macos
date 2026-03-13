import Combine
import Foundation

class RQDashboardService: ObservableObject {
    @Published var queues: [Queue] = []
    @Published var isLoading = false
    @Published var error: String?
    @Published var connectionStatus: ConnectionStatus = .disconnected
    
    var baseURL: URL
    var credentials: URLCredential
    private var timer: Timer?
    
    enum ConnectionStatus {
        case connected
        case disconnected
        case error(String)
    }
    
    init(baseURL: String = "https://claim-automation-iso-1be55f5ec95e.herokuapp.com/rq/dashboard/") {
        guard let url = URL(string: baseURL) else {
            self.baseURL = URL(string: "https://claim-automation-iso-1be55f5ec95e.herokuapp.com/rq/dashboard/")!
            self.connectionStatus = .error("Invalid URL")
            self.credentials = URLCredential(user: "rq_admin", password: "rq_pass", persistence: .permanent)
            return
        }
        self.baseURL = url
        self.credentials = URLCredential(user: "rq_admin", password: "rq_pass", persistence: .permanent)
    }
    
    func startPolling(interval: TimeInterval = 2.0) {
        fetchQueues()
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.fetchQueues()
        }
    }
    
    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }
    
    func fetchQueues() {
        isLoading = true
        
        let url = baseURL.appendingPathComponent("/0/data/queues.json")
        var request = URLRequest(url: url)
        let authString = "\(credentials.user ?? "rq_admin"):\(credentials.password ?? "rq_pass")"
        if let authData = authString.data(using: .utf8) {
            let token = authData.base64EncodedString()
            request.setValue("Basic \(token)", forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.error = error.localizedDescription
                    self?.connectionStatus = .error(error.localizedDescription)
                    return
                }
                
                guard let data = data else {
                    self?.error = "No data received"
                    self?.connectionStatus = .error("No data received")
                    return
                }
                
                do {
                    let decoder = JSONDecoder()
                    let response = try decoder.decode(QueuesResponse.self, from: data)
                    self?.queues = response.queues.sorted { $0.name < $1.name }
                    self?.connectionStatus = .connected
                    self?.error = nil
                } catch {
                    self?.error = "Failed to decode response: \(error.localizedDescription)"
                    self?.connectionStatus = .error("Decode error")
                }
            }
        }.resume()
    }
    
    deinit {
        stopPolling()
    }
}
