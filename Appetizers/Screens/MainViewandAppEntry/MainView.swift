//
//  MainView.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/24/25.
//

import SwiftUI

struct MainView: View {
    
    @StateObject var databaseManager = DatabaseManager.shared
    
    var body: some View {
        Group {
            if databaseManager.isLoggedIn {
                AppetizerTabView()
            } else {
                LoginView()
            }
        }
        .environmentObject(databaseManager)
    }
}

#Preview {
    MainView()
}
