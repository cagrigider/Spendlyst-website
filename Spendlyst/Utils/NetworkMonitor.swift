//
//  NetworkMonitor.swift
//  Spendlyst
//
//  Created by Gider, Cagri on 21.11.2025.
//

import Foundation
import Network
import Combine

class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    @Published var isConnected: Bool = true
    @Published var connectionType: NWInterface.InterfaceType?
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    private init() {
        startMonitoring()
    }
    
    func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = path.status == .satisfied
                self?.connectionType = path.availableInterfaces.first?.type
            }
        }
        monitor.start(queue: queue)
    }
    
    func stopMonitoring() {
        monitor.cancel()
    }
    
    deinit {
        stopMonitoring()
    }
}

// MARK: - Network Error Handling

enum NetworkError: LocalizedError {
    case noConnection
    case timeout
    case serverError(Int)
    case invalidResponse
    case decodingError
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .noConnection:
            return "network.error.noConnection".localized
        case .timeout:
            return "network.error.timeout".localized
        case .serverError(let code):
            return "Server error \(code)"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError:
            return "Failed to decode response"
        case .unknown(let error):
            return error.localizedDescription
        }
    }
    
    var isRetryable: Bool {
        switch self {
        case .noConnection, .timeout, .serverError:
            return true
        case .invalidResponse, .decodingError, .unknown:
            return false
        }
    }
}

// MARK: - Network Request Helper

struct NetworkRequest {
    /// Executes a network request with automatic retry and error handling
    static func execute<T>(
        maxRetries: Int = 3,
        retryDelay: TimeInterval = 1.0,
        request: @escaping () async throws -> T
    ) async throws -> T {
        var attempts = 0
        var lastError: Error?
        
        while attempts < maxRetries {
            do {
                // Check network connectivity before attempting
                let isConnected = await MainActor.run { NetworkMonitor.shared.isConnected }
                guard isConnected else {
                    throw NetworkError.noConnection
                }
                
                return try await request()
                
            } catch {
                lastError = error
                attempts += 1
                
                // Determine if we should retry
                let shouldRetry: Bool
                if let networkError = error as? NetworkError {
                    shouldRetry = networkError.isRetryable
                } else if let urlError = error as? URLError {
                    shouldRetry = urlError.code == .timedOut ||
                                  urlError.code == .notConnectedToInternet ||
                                  urlError.code == .networkConnectionLost
                } else {
                    shouldRetry = false
                }
                
                if !shouldRetry || attempts >= maxRetries {
                    break
                }
                
                // Wait before retrying (exponential backoff)
                try await Task.sleep(nanoseconds: UInt64(retryDelay * pow(2.0, Double(attempts - 1)) * 1_000_000_000))
            }
        }
        
        throw lastError ?? NetworkError.unknown(NSError(domain: "Unknown", code: -1))
    }
}


