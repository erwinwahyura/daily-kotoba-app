//
//  SettingsView.swift
//  Kotoba
//
//  Created by Kotoba Team
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedLevel = "N4"

    var body: some View {
        NavigationView {
            Form {
                Section("Account") {
                    if let user = authVM.currentUser {
                        Text("Email: \(user.email)")
                    }
                }

                Section("Learning") {
                    Picker("JLPT Level", selection: $selectedLevel) {
                        Text("N5").tag("N5")
                        Text("N4").tag("N4")
                        Text("N3").tag("N3")
                        Text("N2").tag("N2")
                        Text("N1").tag("N1")
                    }
                }

                Section {
                    Button("Logout", role: .destructive) {
                        authVM.logout()
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
