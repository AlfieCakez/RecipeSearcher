//
//  SignUpView.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/24/25.
//

import SwiftUI

import SwiftUI

struct SignUpView: View {
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var databaseManager: DatabaseManager
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Sign Up")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            TextField("Username", text: $username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.none)
            
            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .autocapitalization(.none)
                .keyboardType(.emailAddress)
            
            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            SecureField("Confirm Password", text: $confirmPassword)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            Button("Sign Up") {
                if password != confirmPassword {
                    alertMessage = "Passwords don't match"
                    showingAlert = true
                    return
                }
                
                if databaseManager.usernameExists(username) {
                    alertMessage = "Username already exists"
                    showingAlert = true
                    return
                }
                
                if databaseManager.emailExists(email) {
                    alertMessage = "Email already exists"
                    showingAlert = true
                    return
                }
                
                if databaseManager.createUser(username: username, email: email, password: password) {
                    dismiss()
                } else {
                    showingAlert = true
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty)
        }
        .padding()
        .alert("Sign Up Error", isPresented: $showingAlert) {
            Button("OK") {
                if databaseManager.errorMessage != nil {
                    databaseManager.clearError()
                }
            }
        } message: {
            Text(alertMessage.isEmpty ? (databaseManager.errorMessage ?? "Unknown error") : alertMessage)
        }
        .onChange(of: databaseManager.errorMessage) { _, newValue in
            if newValue != nil {
                alertMessage = ""
                showingAlert = true
            }
        }
    }
}

#Preview {
    SignUpView().environmentObject(DatabaseManager.shared)
}
