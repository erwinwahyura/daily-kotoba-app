//
//  ProgressViewModel.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

@MainActor
class ProgressViewModel: ObservableObject {
    @Published var progress: UserProgress?
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadProgress() async {
        isLoading = true

        do {
            progress = try await APIService.shared.request(
                endpoint: APIConstants.progress,
                requiresAuth: true
            )
        } catch {
            errorMessage = "Failed to load progress: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
