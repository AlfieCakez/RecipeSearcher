//
//  AppetizerListCell.swift
//  Appetizers
//
//  Created by Alfred Carra on 8/29/25.
//

import SwiftUI

struct MealListCell: View {
    
    let meal: Meal
    
    var body: some View {
        HStack {
            AsyncImage(url: URL(string: meal.imageURL)) {image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width:120, height: 90)
                    .cornerRadius(8)
            }

            placeholder: {
                Image(systemName: "photo")
                .frame(width:120, height: 90)
                .cornerRadius(8)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(meal.name)
                    .font(.title2)
                    .fontWeight(.medium)
                Text(meal.id)
                    .foregroundColor(.secondary)
                    .fontWeight(.semibold)
                    
            }
            .padding(.leading)
        }
    }
}

#Preview {
    MealListCell(meal: MockData.sampleMeal)
}
