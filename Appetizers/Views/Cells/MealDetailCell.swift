//
//  MealDetailCell.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/3/25.
//

import SwiftUI

struct MealDetailCell: View {
    
    let meal: Meal
    var body: some View {
        VStack(spacing:20) {
            Text(meal.name)
                .font(.title2)
                .fontWeight(.semibold)
            ScrollView{
                Text(meal.instructions)
                    .multilineTextAlignment(.center)
                    .font(.body)
            }
        }
    }
}

#Preview {
    MealDetailCell(meal: MockData.sampleMeal)
}
