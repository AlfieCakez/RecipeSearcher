//
//  ListViewModel.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/5/25.
//

import Foundation
import UIKit
import PrintingKit

class ListViewModel: ObservableObject {
    @Published var alertItem: AlertItem?
    @Published var isPrinting = false // Use a state variable to manage the print process
    
    // A function to prepare the view for printing
    func prepareAndPrint(meals: [Meal]) {
        self.isPrinting = true // Start the loading indicator
        
        let dispatchGroup = DispatchGroup()
        var mealImages: [String: UIImage] = [:]
        
        for meal in meals {
            dispatchGroup.enter()
            NetworkManager.shared.downloadImage(fromURLString: meal.imageURL) { image in
                if let image = image {
                    mealImages[meal.id] = image
                }
                dispatchGroup.leave()
            }
        }
        
        // Wait for all images to be downloaded
        dispatchGroup.notify(queue: .main) {
            // Ensure the entire printing process happens on the main thread
            DispatchQueue.main.async {
                // Initialize the Printer instance here
                let printer = Printer()
                
                // Once all images are downloaded, render and print the PDFExportView
                let pdfExportView = PDFExportView(meals: meals, mealImages: mealImages)
                do {
                    try printer.printView(pdfExportView)
                } catch {
                    print("Printing error: \(error.localizedDescription)")
                    // Note: AlertContext is not provided in your files, so this might need to be adjusted
                    
                }
                self.isPrinting = false // Stop the loading indicator
            }
        }
    }
}
