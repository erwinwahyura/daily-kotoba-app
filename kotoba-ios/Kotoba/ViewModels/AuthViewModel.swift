//
//  AuthViewModel.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    init() {
        checkAuthStatus()
    }

    func checkAuthStatus() {
        if KeychainService.shared.getToken() != nil {
            Task {
                do {
                    currentUser = try await AuthService.shared.getCurrentUser()
                    isAuthenticated = true
                } catch {
                    // Token expired or invalid
                    logout()
                }
            }
        }
    }

    func register(email: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let response = try await AuthService.shared.register(email: email, password: password)
            KeychainService.shared.saveToken(response.token)
            currentUser = response.user
            isAuthenticated = true
        } catch {
            errorMessage = "Registration failed: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let response = try await AuthService.shared.login(email: email, password: password)
            KeychainService.shared.saveToken(response.token)
            currentUser = response.user
            isAuthenticated = true
        } catch {
            errorMessage = "Login failed: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func logout() {
        KeychainService.shared.deleteToken()
        currentUser = nil
        isAuthenticated = false
    }
}
