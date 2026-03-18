//
//  WebSocketRepositoryImpl.swift
//  DataWebSocket
//
//  Created by Yeonghak Woo on 3/18/26.
//

import DomainWebSocket

// Domain의 WebSocketRepository을 구현한다. DataSource에 필요한 작업을 요청하고 Stream을 받는다.
public struct WebSocketRepositoryImpl: WebSocketRepository {
  
  // MARK: - DataSource
  
  private let dataSource: WebSocketDataSource
  
  // MARK: - Initializer
  
  public init(dataSource: WebSocketDataSource) {
    self.dataSource = dataSource
  }
  
  // MARK: - Implementation
  
  /// 소켓 연결
  public func connect() {
    dataSource.connect()
  }
  
  /// WebSocket 서버로 메세지 전달
  public func sendMessage(text: String) async throws {
    try await dataSource.send(message: text)
  }
  
  /// WebSocket으로부터 받는 메세지를 내려주는 역할
  public var messageStream: AsyncStream<String> {
    dataSource.messagePublisher
  }
}

