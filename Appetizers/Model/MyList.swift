//
//  Order.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/5/25.
//

import SwiftUI

//viewmodel vs environment-- environment is accessible from many views

final class MyList: ObservableObject {
    
    @Published var items: [Meal] = []
    
    var totalRecipes: Int{
        items.count
        
    }
    
    func add(_ meal: Meal) {
        items.append(meal)
    }
    func deleteItems(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }
    
    
    
}


