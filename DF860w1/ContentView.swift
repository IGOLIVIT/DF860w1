//
//  ContentView.swift
//  DF860w1
//

import SwiftUI

struct ContentView: View {
    @StateObject private var appState = AppState()

    var body: some View {
        Group {
            if appState.hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .environmentObject(appState)
    }
}

#Preview("iPhone SE") {
    ContentView()
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("iPhone 15 Pro Max") {
    ContentView()
        .previewDevice(PreviewDevice(rawValue: "iPhone 15 Pro Max"))
}

#Preview("iPad Air 11-inch") {
    ContentView()
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M3)"))
}
