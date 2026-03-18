//
//  WebSocketDataSource.swift
//  DataWebSocket
//
//  Created by Yeonghak Woo on 3/18/26.
//

import Foundation

import CoreWebSocket

public protocol WebSocketDataSource {
  func connect()
  func send(message: String) async throws
  var messagePublisher: AsyncStream<String> { get }
}

public struct WebSocketDataSourceImpl: WebSocketDataSource {
  
  // MARK: - WebSocket
  
  private let serverURL = URL(string: "ws://localhost:8080")!
  private let client: WebSocketClientProtocol
  
  // MARK: - Initializer
  
  public init(client: WebSocketClientProtocol) {
    self.client = client
  }
  
  // MARK: - Implementation
  
  public func connect() {
    client.connect(url: serverURL)
  }
  
  public func send(message: String) async throws {
    try await client.send(message)
  }
  
  public var messagePublisher: AsyncStream<String> {
    client.stream
  }
}
