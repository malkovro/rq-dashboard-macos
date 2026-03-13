import SwiftUI

struct ContentView: View {
    @StateObject private var service = RQDashboardService()
    @State private var showSettings = false
    @State private var customURL = "https://claim-automation-iso-1be55f5ec95e.herokuapp.com/rq/dashboard/"
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("RQ Queue Monitor")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        connectionStatusIndicator
                        
                        Button(action: { service.fetchQueues() }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                        .help("Refresh queues")
                        
                        Button(action: { showSettings = true }) {
                            Image(systemName: "gear")
                                .font(.system(size: 12))
                        }
                        .buttonStyle(.plain)
                        .help("Settings")
                    }
                    .padding(.trailing, 12)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 16)
                .background(Color(.controlBackgroundColor))
                .border(Color(.separatorColor), width: 1)
                
                // Main Content
                if service.queues.isEmpty && !service.isLoading {
                    emptyStateView
                } else {
                    queueListView
                }
            }
            
            if service.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
        .onAppear {
            service.startPolling(interval: 2.0)
        }
        .onDisappear {
            service.stopPolling()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(service: service, isPresented: $showSettings)
        }
    }
    
    @ViewBuilder
    var connectionStatusIndicator: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            
            Text(statusText)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    var statusColor: Color {
        switch service.connectionStatus {
        case .connected:
            return .green
        case .disconnected:
            return .gray
        case .error:
            return .red
        }
    }
    
    var statusText: String {
        switch service.connectionStatus {
        case .connected:
            return "Connected"
        case .disconnected:
            return "Disconnected"
        case .error(let msg):
            return "Error: \(msg)"
        }
    }
    
    @ViewBuilder
    var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No Queues Found")
                .font(.headline)
            
            Text("Make sure RQ Dashboard is running and accessible at the configured URL")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Check Settings") {
                showSettings = true
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.controlBackgroundColor))
    }
    
    var queueListView: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(service.queues) { queue in
                    QueueCardView(queue: queue)
                }
            }
            .padding(16)
        }
        .background(Color(.controlBackgroundColor))
    }
}

#Preview {
    ContentView()
}
