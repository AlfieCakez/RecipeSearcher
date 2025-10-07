//
//  OrderView.swift
//  Appetizers
//
//  Created by Alfred Carra on 8/29/25.
//

import SwiftUI
import PrintingKit

struct ListView: View {
    @EnvironmentObject var myList: MyList
    @StateObject private var viewModel = ListViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                if myList.items.isEmpty {
                    EmptyState(imageName: "empty-order",
                               message: "No recipes in book.\nAdd an item to your recipe book!")
                } else {
                    recipesList
                    exportButton
                }
            }
            .navigationTitle("😍 My Recipes")
            .alert(item: $viewModel.alertItem) { alertItem in
                Alert(title: alertItem.title, message: alertItem.message, dismissButton: alertItem.dismissButton)
            }
            .overlay(
                Group {
                    if viewModel.isPrinting {
                        LoadingView()
                    }
                }
            )
        }
    }
    
    private var recipesList: some View {
        List {
            ForEach(myList.items) { meal in
                MealListCell(meal: meal)
            }
            .onDelete(perform: myList.deleteItems)
        }
        .listStyle(InsetGroupedListStyle())
    }
    
    private var exportButton: some View {
        Button {
            viewModel.prepareAndPrint(meals: myList.items)
        } label: {
            MealAddButton(title: Text("Export my ^[\(myList.totalRecipes) recipe](inflect: true)"))
        }
        .padding(.bottom, 25)
    }
}

#Preview {
    ListView().environmentObject(MyList())
}
