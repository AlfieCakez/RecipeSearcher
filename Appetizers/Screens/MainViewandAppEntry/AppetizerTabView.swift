import SwiftUI

struct AppetizerTabView: View {
    @StateObject var databaseManager = DatabaseManager.shared
    
    var body: some View {
        TabView {
            MealListView()
                .tabItem {
                    Image(systemName: "house")
                    Text("Home")
                }
            
            // Check if the user is logged in to show the correct view
            if databaseManager.isLoggedIn {
                NavigationStack {
                    AccountView()
                }
                .tabItem {
                    Image(systemName: "person")
                    Text("Account")
                }
            } else {
                NavigationStack {
                    LoginView()
                }
                .tabItem {
                    Image(systemName: "person")
                    Text("Account")
                }
            }
            
            ListView()
                .tabItem {
                    Image(systemName: "bag")
                    Text("List")
                }
        }
        .accentColor(Color("brandPrimary"))
        .environmentObject(databaseManager) // Pass the DatabaseManager to all subviews
    }
}

#Preview {
    AppetizerTabView().environmentObject(MyList())
}
