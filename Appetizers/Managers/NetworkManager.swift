//
//  NetworkManager.swift
//  Appetizers
//
//  Created by Alfred Carra on 8/29/25.
//

import UIKit


final class NetworkManager {
    static let shared = NetworkManager()
    private let cache = NSCache<NSString, UIImage>()
    
    static let baseURL = "https://www.themealdb.com/api/json/v1/1/"
    
    private init() {}
    
    func retrieveMealsFromDB(for searchText: String, completed: @escaping (Result<[Meal], APError>) -> Void) {
        let mealURL = NetworkManager.baseURL + "search.php?s=\(searchText)"
        
        guard let url = URL(string: mealURL) else {
            completed(.failure(.invalidURL))
            print("Error 1")
            return
        }
        
        let task = URLSession.shared.dataTask(with: URLRequest(url:url)) { data, response, error in
            if let _ = error {
                completed(.failure(.unableToComplete))
                print("Error 2")
                return
            }
            guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
                completed(.failure(.invalidResponse))
                print("Error 3")
            return
            }
            guard let data = data else {
                completed(.failure(.invalidData))
                print("Error 4")
                return
            }
            do {
                let decoder = JSONDecoder()
                let decodedResponse = try decoder.decode(MealResponse.self, from: data)
                completed(.success(decodedResponse.meals))
                
            } catch {
                completed(.failure(.invalidData))
                print("Error 5")
            }
            
            
        }
        task.resume()
                                              
    }
    
    func downloadImage(fromURLString urlString: String, completed: @escaping (UIImage?) -> Void) {
        
        let cacheKey = NSString(string: urlString)
        
        if let image = cache.object(forKey: cacheKey) {
            completed(image)
            return
        }
        guard let url = URL(string: urlString) else {
            completed(nil)
            return
        }
        let task = URLSession.shared.dataTask(with: URLRequest(url:url)) { data, response, error in
            
            guard let data = data, let image = UIImage(data:data) else{
                completed(nil)
                return
            }
            
            self.cache.setObject(image, forKey: cacheKey)
            completed(image)
            
        }
        task.resume()
    }
   
}
