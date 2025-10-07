//
//  LoginView.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/24/25.
//

import SwiftUI

struct LoginView: View {
    @State private var username = ""
    @State private var password = ""
    @State private var showingAlert = false
    
    @EnvironmentObject var databaseManager: DatabaseManager
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Login")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            TextField("Username", text: $username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.none)
            
            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            Button("Login") {
                if !databaseManager.authenticateUser(username: username, password: password) {
                    showingAlert = true
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(username.isEmpty || password.isEmpty)
            
            NavigationLink("Don't have an account? Sign up", destination: SignUpView())
        }
        .padding()
        .alert("Login Error", isPresented: $showingAlert) {
            Button("OK") {
                databaseManager.clearError()
            }
        } message: {
            Text(databaseManager.errorMessage ?? "Unknown error")
        }
        .onChange(of: databaseManager.errorMessage) { _, newValue in
            if newValue != nil {
                showingAlert = true
            }
        }
    }
}

#Preview {
    LoginView().environmentObject(DatabaseManager.shared)
}
