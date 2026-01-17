//
//  AuthService.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import Foundation

class AuthService {
    static let shared = AuthService()

    func register(email: String, password: String) async throws -> AuthResponse {
        let body = ["email": email, "password": password]
        let bodyData = try JSONEncoder().encode(body)

        return try await APIService.shared.request(
            endpoint: APIConstants.authRegister,
            method: "POST",
            body: bodyData
        )
    }

    func login(email: String, password: String) async throws -> AuthResponse {
        let body = ["email": email, "password": password]
        let bodyData = try JSONEncoder().encode(body)

        return try await APIService.shared.request(
            endpoint: APIConstants.authLogin,
            method: "POST",
            body: bodyData
        )
    }

    func getCurrentUser() async throws -> User {
        let response: AuthResponse = try await APIService.shared.request(
            endpoint: APIConstants.authMe,
            requiresAuth: true
        )
        return response.user
    }
}
