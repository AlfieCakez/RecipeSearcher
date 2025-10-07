//
//  AccountViewModel.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/24/25.
//

import Foundation
import SwiftUI
import PhotosUI

final class AccountViewModel: ObservableObject {
    
    @Published var alertItem: AlertItem?
    @Published var avatarImage: Image?
    
    private let databaseManager: DatabaseManager
    
    init(databaseManager: DatabaseManager) {
        self.databaseManager = databaseManager
        // Set the avatar image from the database on initialization
        if let imageData = databaseManager.currentUser?.imageData, let uiImage = UIImage(data: imageData) {
            self.avatarImage = Image(uiImage: uiImage)
        }
    }
    
    @Published var photosPickerItem: PhotosPickerItem? {
        didSet {
            if let photosPickerItem {
                Task {
                    if let data = try? await photosPickerItem.loadTransferable(type: Data.self) {
                        if let uiImage = UIImage(data: data) {
                            await MainActor.run {
                                self.avatarImage = Image(uiImage: uiImage)
                                // Update the user's data in the database manager
                                if let user = databaseManager.currentUser {
                                    user.imageData = data
                                    databaseManager.saveUserProfile(user)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    func saveChanges() {
        guard let user = databaseManager.currentUser, isValidForm(for: user) else {
            return
        }
        
        databaseManager.saveUserProfile(user)
        alertItem = AlertContext.userSaveSuccess
    }
    
    // Updated to take a user object to perform validation
    func isValidForm(for user: User) -> Bool {
        guard !user.firstName.isEmpty && !user.lastName.isEmpty && !user.email.isEmpty else {
            alertItem = AlertContext.invalidForm
            return false
        }
        
        guard user.email.isValidEmail else {
            alertItem = AlertContext.invalidEmail
            return false
        }
        
        return true
    }
}
