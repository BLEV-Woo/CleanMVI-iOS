//
//  NetworkClient.swift
//  CoreNetwork
//
//  Created by Yeonghak Woo on 3/10/26.
//

import Foundation

// 공용 네트워크 클라이언트. Data의 API·DataSource가 Endpoint와 baseURL로 호출한다.
// MARK: - HTTP Method

public enum HTTPMethod: String {
  case get     = "GET"
  case post    = "POST"
  case put     = "PUT"
  case patch   = "PATCH"
  case delete  = "DELETE"
}

// MARK: - Network Error

public enum NetworkError: Error {
  case invalidURL
  case invalidResponse
  case httpStatusCode(Int, Data)
  case decoding(Error)
  case underlying(Error)
}

// MARK: - Endpoint

public struct Endpoint {
  public let path: String
  public let method: HTTPMethod
  public let queryItems: [URLQueryItem]
  public let headers: [String: String]
  public let body: Data?

  public init(
    path: String,
    method: HTTPMethod = .get,
    queryItems: [URLQueryItem] = [],
    headers: [String: String] = [:],
    body: Data? = nil
  ) {
    self.path = path
    self.method = method
    self.queryItems = queryItems
    self.headers = headers
    self.body = body
  }
}

// MARK: - NetworkClient Protocol

public protocol NetworkClient {
  func request<T: Decodable>(
    _ endpoint: Endpoint,
    baseURL: URL
  ) async throws -> T
}

// MARK: - Default Implementation

public final class DefaultNetworkClient: NetworkClient {

  // MARK: - Properties

  private let session: URLSession
  private let decoder: JSONDecoder

  // MARK: - Initializer

  public init(
    session: URLSession = .shared,
    decoder: JSONDecoder = JSONDecoder()
  ) {
    self.session = session
    self.decoder = decoder
  }

  // MARK: - NetworkClient

  public func request<T: Decodable>(
    _ endpoint: Endpoint,
    baseURL: URL
  ) async throws -> T {
    let urlRequest = try makeURLRequest(endpoint: endpoint, baseURL: baseURL)

    do {
      let (data, response) = try await session.data(for: urlRequest)
      let validatedData = try validate(data: data, response: response)
      return try decode(T.self, from: validatedData)
    } catch let error as NetworkError {
      throw error
    } catch {
      throw NetworkError.underlying(error)
    }
  }
}

// MARK: - Private Helpers

private extension DefaultNetworkClient {

  func makeURLRequest(endpoint: Endpoint, baseURL: URL) throws -> URLRequest {
    guard var components = URLComponents(
      url: baseURL,
      resolvingAgainstBaseURL: false
    ) else {
      throw NetworkError.invalidURL
    }

    // baseURL의 path 뒤에 Endpoint path를 붙인다.
    components.path = components.path.appending(endpoint.path)

    if !endpoint.queryItems.isEmpty {
      components.queryItems = endpoint.queryItems
    }

    guard let url = components.url else {
      throw NetworkError.invalidURL
    }

    var request = URLRequest(url: url)
    request.httpMethod = endpoint.method.rawValue
    request.allHTTPHeaderFields = endpoint.headers
    request.httpBody = endpoint.body

    return request
  }

  func validate(data: Data, response: URLResponse) throws -> Data {
    guard let httpResponse = response as? HTTPURLResponse else {
      throw NetworkError.invalidResponse
    }

    guard (200..<300).contains(httpResponse.statusCode) else {
      throw NetworkError.httpStatusCode(httpResponse.statusCode, data)
    }

    return data
  }

  func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
    do {
      return try decoder.decode(T.self, from: data)
    } catch {
      throw NetworkError.decoding(error)
    }
  }
}

