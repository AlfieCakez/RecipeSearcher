//
//  PDFExportView.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/15/25.
//

import SwiftUI
import UIKit

struct PDFExportView: View {
let meals: [Meal]
var mealImages: [String: UIImage]

var body: some View {
        VStack {
            Text("Recipes to Print: ")
                .font(.title)
                .fontWeight(.bold)
            
            ForEach(meals) { meal in
                Section {
                    Text("Meal: \(meal.name)")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    if let image = mealImages[meal.id] {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else {
                        // Display a placeholder for any images that failed to load
                        Image("placeholder-image") // A static placeholder image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    }
                    
                    Text("Instructions: \(meal.instructions)")
                        .font(.caption)
                        .fontWeight(.semibold)
                }
            }
        }
    }
}



#Preview {
//   // Create a mock dictionary for the mealImages parameter.
// Use `MockData.listItems` to get the sample meals.
// Create a dummy image (e.g., a solid color) or use a placeholder image from your assets.
// In this example, we create a simple red rectangle image.
let mockImages: [String: UIImage] = {
    var images = [String: UIImage]()
    for meal in MockData.listItems {
        // Using a sample system image for the preview.
        // Replace with a real mock image if needed.
        if let placeholderImage = UIImage(systemName: "photo.fill") {
            images[meal.id] = placeholderImage
        }
    }
    return images
}()

return PDFExportView(meals: MockData.listItems, mealImages: mockImages)
}
