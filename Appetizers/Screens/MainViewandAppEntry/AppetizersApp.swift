//
//  AppetizersApp.swift
//  Appetizers
//
//  Created by Alfred Carra on 8/29/25.
//

//9:18:41

import SwiftUI
import SQLite3
@main
struct AppetizersApp: App {
    
    @StateObject var myList = MyList()
    
    var body: some Scene {
        WindowGroup {
            AppetizerTabView().environmentObject(myList)
        }
    }
}
