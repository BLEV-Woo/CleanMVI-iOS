//
//  WebSocketUseCase.swift
//  DomainWebSocket
//
//  Created by Yeonghak Woo on 3/18/26.
//

public protocol WebSocketUseCaseProtocol {
  func executeConnect()
  func executeSend(text: String) async throws
  func observeMessages() -> AsyncStream<String>
}

public struct WebSocketUseCase: WebSocketUseCaseProtocol {
  
  // MARK: - Repository
  
  private let repository: WebSocketRepository
  
  // MARK: - Initializer
  
  public init(repository: WebSocketRepository) {
    self.repository = repository
  }
  
  // MARK: - Implementation
  
  public func executeConnect() {
    repository.connect()
  }
  
  public func executeSend(text: String) async throws {
    try await repository.sendMessage(text: text)
  }
  
  public func observeMessages() -> AsyncStream<String> {
    repository.messageStream
  }
}
