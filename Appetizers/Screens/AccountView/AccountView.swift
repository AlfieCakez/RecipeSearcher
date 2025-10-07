//
//  AccountView.swift
//  Appetizers
//
//  Created by Alfred Carra on 8/29/25.
//

import SwiftUI
import PhotosUI

struct AccountView: View {
    
    @EnvironmentObject var databaseManager: DatabaseManager
    
    // Pass the environment object to the view model's initializer
    @StateObject private var viewModel: AccountViewModel
    
    init() {
        _viewModel = StateObject(wrappedValue: AccountViewModel(databaseManager: DatabaseManager.shared))
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Conditionally display the account view if a user is logged in
                if databaseManager.isLoggedIn {
                    Form {
                        Section(header: Text("Personal Info")) {
                            TextField("First Name", text: Binding(
                                get: { databaseManager.currentUser?.firstName ?? "" },
                                set: { databaseManager.currentUser?.firstName = $0 }
                            ))
                            .autocorrectionDisabled(true)
                            
                            TextField("Last Name", text: Binding(
                                get: { databaseManager.currentUser?.lastName ?? "" },
                                set: { databaseManager.currentUser?.lastName = $0 }
                            ))
                            .autocorrectionDisabled(true)
                            
                            TextField("Email", text: Binding(
                                get: { databaseManager.currentUser?.email ?? "" },
                                set: { databaseManager.currentUser?.email = $0 }
                            ))
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .autocorrectionDisabled(true)
                            
                            DatePicker("Birthdate", selection: Binding(
                                get: { databaseManager.currentUser?.birthDate ?? Date() },
                                set: { databaseManager.currentUser?.birthDate = $0 }
                            ), displayedComponents: .date)
                            
                            Button {
                                viewModel.saveChanges()
                            } label: {
                                Text("Save Changes")
                            }
                        }
                        
                        Section(header: Text("Requests")) {
                            Toggle("Extra Napkins", isOn: Binding(
                                get: { databaseManager.currentUser?.extraNapkins ?? false },
                                set: { databaseManager.currentUser?.extraNapkins = $0 }
                            ))
                            Toggle("Frequent Refills", isOn: Binding(
                                get: { databaseManager.currentUser?.frequentNapkins ?? false },
                                set: { databaseManager.currentUser?.frequentNapkins = $0 }
                            ))
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .brandPrimary))
                    }
                    .autocorrectionDisabled(true)
                } else {
                    // Display a message and a link to log in if no user is found
                    VStack(spacing: 20) {
                        Text("You are not logged in.")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        
                        Text("Please go to the 'Account' tab to log in or sign up.")
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    Spacer()
                }
            }
            .navigationTitle("😳Account")
            .onAppear {
                // retrieveUser method does not exist on this viewModel in your uploaded code, but the logic
                // for retrieving the user should be handled by the DatabaseManager when logging in.
            }
            .alert(item: $viewModel.alertItem) { alertItem in
                Alert(title: alertItem.title,
                      message: alertItem.message,
                      dismissButton: alertItem.dismissButton)
            }
        }
    }
}

#Preview {
    AccountView().environmentObject(DatabaseManager.shared)
}
