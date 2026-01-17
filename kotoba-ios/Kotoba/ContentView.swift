//
//  ContentView.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedTab = 0
    @State private var showPlacementTest = false

    var body: some View {
        Group {
            if !authVM.isAuthenticated {
                LoginView()
            } else if shouldShowPlacementTest {
                PlacementTestView()
                    .onDisappear {
                        showPlacementTest = false
                    }
            } else {
                MainTabView(selectedTab: $selectedTab)
            }
        }
    }

    private var shouldShowPlacementTest: Bool {
        // Check if user has completed placement test
        // This could be tracked in user model or UserDefaults
        return false  // Placeholder
    }
}

struct MainTabView: View {
    @Binding var selectedTab: Int

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Today", systemImage: "house.fill")
                }
                .tag(0)

            KotobaProgressView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.fill")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(2)
        }
    }
}
