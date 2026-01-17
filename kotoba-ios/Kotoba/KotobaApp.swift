//
//  KotobaApp.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import SwiftUI

@main
struct KotobaApp: App {
    @StateObject private var authVM = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authVM)
                .onOpenURL { url in
                    handleDeepLink(url)
                }
        }
    }

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "kotoba" else { return }

        // Handle widget tap: kotoba://word/{id}
        if url.host == "word" {
            // Navigate to word detail
            // This requires NavigationStack coordination
            print("Deep link to word: \(url.lastPathComponent)")
        }
    }
}
