//
//  CleanMVIApp.swift
//  CleanMVI
//
//  Created by Yeonghak Woo on 3/10/26.
//

import SwiftUI

import FeatureMain
import SharedNavigation

// DI에서 MainStore를 resolve해서 MainView에 넣는다.
@main
struct CleanMVIApp: App {
  
  private let container = AppDIContainer()
  
  var body: some Scene {
    WindowGroup {
      AppRootView(
        router: container.resolve(NavigationRouter.self),
        mainStore: container.resolve(MainStore.self)
      )
    }
  }
}

struct AppRootView: View {
  
  // MARK: - Properties
  
  @ObservedObject private var router: NavigationRouter
  @StateObject private var mainStore: MainStore
  
  // MARK: - Initializer
  
  init(router: NavigationRouter, mainStore: MainStore) {
    self.router = router
    self._mainStore = .init(wrappedValue: mainStore)
  }
  
  var body: some View {
    NavigationStack(path: $router.path) {
      MainView.make(mainStore: mainStore)
        .navigationDestination(for: Route.self) { route in
          viewDestination(route)
        }
    }
    .sheet(
      isPresented: Binding(
        get: { router.presentedSheet != nil },
        set: { if !$0 { router.dismissSheet() } }
      )
    ) {
      if let sheet = router.presentedSheet {
        sheetContent(sheet)
      }
    }
  }
  
  @ViewBuilder
  private func viewDestination(_ route: Route) -> some View {
    switch route {
    case .socket:
      Color.red
    }
  }
  
  @ViewBuilder
  private func sheetContent(_ route: SheetRoute) -> some View {
    switch route {
    case .credits:
      Color.blue
    }
  }
}
