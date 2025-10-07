//
//  Appetizer.swift
//  Appetizers
//
//  Created by Alfred Carra on 8/29/25.
//

import Foundation

// name properties the same as in json, confirms to codable so its okay
// codable conforms to encodable and decodable
// decodable- download -- all we need
// encodable - we manipulate it, and send it back to the database.
struct Meal : Decodable, Identifiable {
    
    // create these as optionals and i wont be required to hit every point
    
    let idMeal: String?
    let strMeal: String?
    let strMealThumb:String?
    let strInstructions: String?
    
    var id: String{ idMeal ?? "No value found"}
    var name: String{strMeal ?? "No name found"}
    var imageURL: String {strMealThumb ?? "https://www.google.com/url?sa=i&url=https%3A%2F%2Fwww.vecteezy.com%2Ffree-vector%2Fbroken-link&psig=AOvVaw3na-EP12eLHSNZbWWr5-UK&ust=1758121673777000&source=images&cd=vfe&opi=89978449&ved=0CBYQjRxqFwoTCKDG6eDH3Y8DFQAAAAAdAAAAABAE" }
    var instructions: String {strInstructions ?? "Could not find instructions"}
    
    
}

struct MealResponse: Decodable {
    let meals : [Meal]
    
}

struct MockData {
    static let sampleMeal = Meal(idMeal: "001", strMeal: "Test Meal", strMealThumb: "https://www.themealdb.com/images/media/meals/vwrpps1503068729.jpg", strInstructions: "You cook it like this")
    
    static let meals = [sampleMeal, sampleMeal, sampleMeal , sampleMeal]
    
    static let sampleMealOne = Meal(idMeal: "001", strMeal: "Test Meal1", strMealThumb: "https://www.themealdb.com/images/media/meals/vwrpps1503068729.jpg", strInstructions: "You cook it like this")
    static let sampleMealTwo = Meal(idMeal: "002", strMeal: "Test Meal2", strMealThumb: "https://www.themealdb.com/images/media/meals/vwrpps1503068729.jpg", strInstructions: "You cook it like this")
    static let sampleMealThree = Meal(idMeal: "003", strMeal: "Test Meal3", strMealThumb: "https://www.themealdb.com/images/media/meals/vwrpps1503068729.jpg", strInstructions: "You cook it like this")
    static let sampleMealFour = Meal(idMeal: "004", strMeal: "Test Meal4", strMealThumb: "https://www.themealdb.com/images/media/meals/vwrpps1503068729.jpg", strInstructions: "You cook it like this")
    
    static let listItems = [sampleMeal,sampleMealTwo,sampleMealThree,sampleMealFour]
    
}

