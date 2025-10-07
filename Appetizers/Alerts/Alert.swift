//
//  Alert.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/2/25.
//

import Foundation
import SwiftUI


struct AlertItem: Identifiable {
    
    let id = UUID()
    let title: Text
    let message: Text
    let dismissButton: Alert.Button
    
}

struct AlertContext {
    
    //MARK: Network Alerts
    static let invalidData = AlertItem(title: Text("Server Error"), message: Text("Data recieved from server is invalid. contact server"), dismissButton: .default(Text("OK")))

    static let invalidResponse = AlertItem(title: Text("Server Error"), message: Text("Invalid Response from server. Try again later or contact support"), dismissButton: .default(Text("OK")))

    static let invalidURL = AlertItem(title: Text("Server Error"), message: Text("Invalid Connection to server, contact support"), dismissButton: .default(Text("OK")))

    static let unableToComplete = AlertItem(title: Text("Server Error"), message: Text("Unable to complete your request at this time, check internet connection."), dismissButton: .default(Text("OK")))
    
    //MARK: Account Alerts
    static let invalidForm = AlertItem(title: Text("Invalid Form"), message: Text("Please fill out all items in the form."), dismissButton: .default(Text("OK")))
    
    static let invalidEmail = AlertItem(title: Text("Invalid Email"), message: Text("Invalid Email. Please check it is correct."), dismissButton: .default(Text("OK")))

    static let userSaveSuccess = AlertItem(title: Text("Profile Saved"), message: Text("Your profile infomraiton was successfully saved."), dismissButton: .default(Text("OK")))

    static let invalidUserData = AlertItem(title: Text("Profile Error"), message: Text("There was an error Saving or retrieving your profile ."), dismissButton: .default(Text("OK")))

    
    
    
}

