import SwiftUI

struct QueueCardView: View {
    let queue: Queue
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(queue.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text("\(queue.count) total job\(queue.count != 1 ? "s" : "")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        statusBadge("Queued", count: queue.jobCounts.queued, color: .blue)
                        statusBadge("Running", count: queue.jobCounts.started, color: .orange)
                    }
                    
                    HStack(spacing: 4) {
                        statusBadge("Finished", count: queue.jobCounts.finished, color: .green)
                        statusBadge("Failed", count: queue.jobCounts.failed, color: .red)
                    }
                }
            }
            
            Divider()
            
            HStack(spacing: 12) {
                jobCountRow("Scheduled", count: queue.jobCounts.scheduled)
                jobCountRow("Deferred", count: queue.jobCounts.deferred)
                jobCountRow("Canceled", count: queue.jobCounts.canceled)
                Spacer()
            }
            .font(.caption)
        }
        .padding(12)
        .background(Color(.controlBackgroundColor))
        .border(Color(.separatorColor), width: 1)
        .cornerRadius(6)
    }
    
    @ViewBuilder
    func statusBadge(_ label: String, count: Int, color: Color) -> some View {
        if count > 0 {
            HStack(spacing: 4) {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
                
                VStack(alignment: .trailing, spacing: 0) {
                    Text(label)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Text("\(count)")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 6)
            .background(color.opacity(0.1))
            .cornerRadius(4)
        }
    }
    
    @ViewBuilder
    func jobCountRow(_ label: String, count: Int) -> some View {
        if count > 0 {
            HStack(spacing: 4) {
                Text(label)
                    .foregroundColor(.secondary)
                
                Text("\(count)")
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
            }
        }
    }
}

#Preview {
    QueueCardView(queue: Queue(
        name: "default",
        count: 42,
        jobCounts: JobCounts(
            queued: 10,
            started: 3,
            finished: 20,
            failed: 2,
            scheduled: 5,
            deferred: 1,
            canceled: 1
        )
    ))
    .padding()
}
