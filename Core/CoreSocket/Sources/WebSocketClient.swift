//
//  WebSocketClient.swift
//  CoreWebSocket
//
//  Created by Yeonghak Woo on 3/18/26.
//

import Foundation

public protocol WebSocketClientProtocol {
  func connect(url: URL)
  func disconnect()
  func send(_ text: String) async throws
  var stream: AsyncStream<String> { get }
}

public final class WebSocketClient: WebSocketClientProtocol {
  
  // MARK: - Properties
  
  private var webSocketTask: URLSessionWebSocketTask?
  private let session = URLSession(configuration: .default)
  private var continuation: AsyncStream<String>.Continuation?
  
  // MARK: - Initializer
  
  public init() {}
  
  // MARK: - Implementation
  
  public lazy var stream: AsyncStream<String> = {
    AsyncStream { self.continuation = $0 }
  }()
  
  public func connect(url: URL) {
    webSocketTask = session.webSocketTask(with: url)
    webSocketTask?.resume()
    receiveMessage()
  }
  
  public func disconnect() {
    webSocketTask?.cancel(with: .goingAway, reason: nil)
    continuation?.finish()
  }
  
  public func send(_ text: String) async throws {
    try await webSocketTask?.send(.string(text))
  }
}

private extension WebSocketClient {
  func receiveMessage() {
    webSocketTask?.receive { [weak self] result in
      switch result {
      case .success(let message):
        if case .string(let text) = message {
          self?.continuation?.yield(text)
        }
        self?.receiveMessage()
      case .failure(let error):
        print("WebSocket Error: \(error)")
      }
    }
  }
}
