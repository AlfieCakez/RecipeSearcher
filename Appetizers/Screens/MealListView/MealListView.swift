//
//  AppetizerListView.swift
//  Appetizers
//
//  Created by Alfred Carra on 8/29/25.
//

import SwiftUI

struct MealListView: View {
    @StateObject var viewModel = MealListViewModel()
   
   
    
    var body: some View {
        
        ZStack{
            NavigationView {
                
                VStack {
                    TextField("Search for a recipe", text: $viewModel.searchText)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        .padding(.horizontal)
                        .onSubmit {
                            viewModel.getMeals(for: viewModel.searchText)
                        }
                    List(viewModel.meals) { meal in
                        MealListCell(meal: meal)
                            .onTapGesture {
                                viewModel.selectedMeal = meal
                                viewModel.isShowingDetail = true
                            }
                    }
                    
                }
                
                .navigationTitle("🍿Meals")
                .disabled(viewModel.isShowingDetail)
            }
            .onAppear {
                viewModel.getMeals(for: "chicken")
            }
            .blur(radius: viewModel.isShowingDetail ? 20 : 0)
            if viewModel.isLoading {
                LoadingView()
            }
            if viewModel.isShowingDetail {
                MealDetailView(meal: viewModel.selectedMeal ?? MockData.sampleMeal,
                               isShowingDetailView: $viewModel.isShowingDetail)
            }
            
        }
        .alert(item: $viewModel.alertItem) { alertItem in
                Alert(title: alertItem.title, message: alertItem.message, dismissButton: alertItem.dismissButton)
        }
    }
}

#Preview {
    MealListView()
}
