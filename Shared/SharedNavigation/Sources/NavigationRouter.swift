//
//  NavigationRouter.swift
//  SharedNavigation
//
//  Created by Yeonghak Woo on 3/18/26.
//

import Foundation
import Combine
import SwiftUI

public protocol NavigationRouterProtocol: AnyObject {
  func push(_ route: Route)
  func pop()
  func popToRoot()
  func presentSheet(_ route: SheetRoute)
  func dismissSheet()
}

public final class NavigationRouter: ObservableObject, NavigationRouterProtocol {
  
  // MARK: - Properties
  
  @Published public var path = NavigationPath()
  @Published public private(set) var presentedSheet: SheetRoute?
  
  // MARK: - Initializer
  
  public init() {}
  
  // MARK: - Implementation
  
  public func push(_ route: Route) {
    DispatchQueue.main.async { [weak self] in
      self?.path.append(route)
    }
  }
  
  public func pop() {
    DispatchQueue.main.async { [weak self] in
      self?.path.removeLast()
    }
  }
  
  public func popToRoot() {
    DispatchQueue.main.async { [weak self] in
      self?.path = NavigationPath()
    }
  }
  
  public func presentSheet(_ route: SheetRoute) {
    presentedSheet = route
  }
  
  public func dismissSheet() {
    presentedSheet = nil
  }
}
