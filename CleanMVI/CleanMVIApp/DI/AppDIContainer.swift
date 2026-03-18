//
//  AppDIContainer.swift
//  CleanMVI
//
//  Created by 우영학 on 3/10/26.
//

import Foundation
import FeatureMain

// Core → DataSource → Repository → UseCase → Store 순으로 조립한다.
public final class AppDIContainer {

  private struct ServiceEntry {
    let factory: (AppDIContainer) -> Any
    var instance: Any?
  }
  
  private var services: [ObjectIdentifier: ServiceEntry] = [:]
  
  // MARK: - Initializer
  
  public init() {
    assembleNavigation()
    assembleCore()
    assembleDataSource()
    assembleRepository()
    assembleUseCase()
    assembleStore()
  }
  
  public func register<Service>(
    _ serviceType: Service.Type,
    factory: @escaping (AppDIContainer) -> Service
  ) {
    let key = ObjectIdentifier(serviceType)
    services[key] = ServiceEntry(
      factory: { container in factory(container) },
      instance: nil
    )
  }
  
  public func registerSingleton<Service>(
    _ serviceType: Service.Type,
    factory: @escaping (AppDIContainer) -> Service
  ) {
    let key = ObjectIdentifier(serviceType)
    services[key] = ServiceEntry(
      factory: { container in
        var entry = container.services[key] ?? ServiceEntry(factory: { _ in () }, instance: nil)
        if let existing = entry.instance as? Service {
          return existing
        }
        let newInstance = factory(container)
        entry.instance = newInstance
        container.services[key] = entry
        return newInstance
      },
      instance: nil
    )
  }
  
  public func resolve<Service>(_ serviceType: Service.Type) -> Service {
    let key = ObjectIdentifier(serviceType)
    guard let entry = services[key],
          let service = entry.factory(self) as? Service else {
      fatalError("No registered service for \(serviceType)")
    }
    return service
  }
}
