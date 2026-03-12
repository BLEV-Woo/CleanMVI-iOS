//
//  CleanMVIApp.swift
//  CleanMVI
//
//  Created by Yeonghak Woo on 3/10/26.
//

import SwiftUI

import FeatureMain

// DI에서 MainStore를 resolve해서 MainView에 넣는다.
@main
struct CleanMVIApp: App {

  private let appDIContainer = AppDIContainer()
  
  var body: some Scene {
    WindowGroup {
      MainView.make(mainStore: appDIContainer.resolve(MainStore.self))
    }
  }
}
