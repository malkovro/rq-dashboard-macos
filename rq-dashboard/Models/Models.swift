import Foundation

// MARK: - Queue Models
struct Queue: Identifiable, Codable {
    var id: String { name }  // Use name as the identifier
    let name: String
    let count: Int
    let jobCounts: JobCounts
    
    enum CodingKeys: String, CodingKey {
        case name
        case count
        case jobCounts = "job_counts"
    }
}

struct JobCounts: Codable {
    let queued: Int
    let started: Int
    let finished: Int
    let failed: Int
    let scheduled: Int
    let deferred: Int
    let canceled: Int
    
    enum CodingKeys: String, CodingKey {
        case queued
        case started
        case finished
        case failed
        case scheduled
        case deferred
        case canceled
    }
}

// MARK: - API Response Models
struct QueuesResponse: Codable {
    let queues: [Queue]
}
