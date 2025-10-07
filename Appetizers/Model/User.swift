//
//  User.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/3/25.
//

import Foundation
import Observation

// Reverting to ObservableObject
class User: ObservableObject, Codable {
    
    // Properties for user profile
    @Published var username = "" // Added this property
    @Published var imageData: Data?
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var email = ""
    @Published var birthDate = Date()
    @Published var extraNapkins: Bool = false
    @Published var frequentNapkins: Bool = false
    
    // Initializer for creating a new user (or retrieving from DB)
    init(username: String? = nil, passwordHash: String? = nil) {
        
    }
    
    // Codable implementation to exclude sensitive data if needed, but not necessary here
    enum CodingKeys: String, CodingKey {
        case username, imageData, firstName, lastName, email, birthDate, extraNapkins, frequentNapkins
    }
    
    // Manual Decodable initializer
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        username = try container.decode(String.self, forKey: .username)
        imageData = try container.decodeIfPresent(Data.self, forKey: .imageData)
        firstName = try container.decode(String.self, forKey: .firstName)
        lastName = try container.decode(String.self, forKey: .lastName)
        email = try container.decode(String.self, forKey: .email)
        birthDate = try container.decode(Date.self, forKey: .birthDate)
        extraNapkins = try container.decode(Bool.self, forKey: .extraNapkins)
        frequentNapkins = try container.decode(Bool.self, forKey: .frequentNapkins)
    }
    
    // Manual Encodable method
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(username, forKey: .username)
        try container.encodeIfPresent(imageData, forKey: .imageData)
        try container.encode(firstName, forKey: .firstName)
        try container.encode(lastName, forKey: .lastName)
        try container.encode(email, forKey: .email)
        try container.encode(birthDate, forKey: .birthDate)
        try container.encode(extraNapkins, forKey: .extraNapkins)
        try container.encode(frequentNapkins, forKey: .frequentNapkins)
    }
}
