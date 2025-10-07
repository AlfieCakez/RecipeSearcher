//
//  AppetizerListViewModel.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/2/25.
//

import Foundation
import SwiftUI



final class MealListViewModel: ObservableObject {
    
    
    @Published var meals:[Meal] = []
    @Published var alertItem: AlertItem?
    
    @Published var isLoading: Bool = false
    @Published var isShowingDetail = false
    @Published var selectedMeal: Meal?
    @Published var searchText = ""
    
    
    @Published var myMeals: Meal?
    
    func getMeals(for: String) {
        isLoading = true
        NetworkManager.shared.retrieveMealsFromDB(for: searchText) { meal in
            
            DispatchQueue.main.async {
                self.isLoading = false
                
                switch meal {
                case .success( let meals):
                    self.meals = meals
                    
                case .failure(let error):
                    switch error{
                        
                    case .invalidResponse:
                        self.alertItem = AlertContext.invalidResponse
                        
                    case .invalidURL:
                        self.alertItem = AlertContext.invalidURL
                        
                    case .invalidData:
                        self.alertItem = AlertContext.invalidData
                        
                    case .unableToComplete:
                        self.alertItem = AlertContext.unableToComplete
                        
                    }
                }
                
            }
            
        }
    }
    
}
enum LoadingState {
    
    case loading
    case success
    case error(APError)
    
}



