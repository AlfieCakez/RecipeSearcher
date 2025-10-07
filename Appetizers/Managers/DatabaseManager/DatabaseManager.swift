//
//  DatabaseManager.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/23/25.
//

import Foundation
import SQLite3
import CryptoKit
import SwiftUI // Required for UIImage and Image

// Reverting to ObservableObject
class DatabaseManager: ObservableObject {
    static let shared = DatabaseManager()
    private var db: OpaquePointer?
    
    // Using @Published for observable properties
    @Published var isLoggedIn = false
    @Published var currentUser: User?
    @Published var errorMessage: String?
    
    private init() {
        openDatabase()
    }
    
    deinit {
        closeDatabase()
    }
    
    // MARK: - Database Setup
    
    private func openDatabase() {
        // Find the documents directory
        do {
            let fileManager = FileManager.default
            let documentDirectory = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            let databaseURL = documentDirectory.appendingPathComponent("UserBase.db")
            
            // Check if the database already exists in the documents directory.
            if !fileManager.fileExists(atPath: databaseURL.path) {
                // If not, create an empty database file.
                if sqlite3_open(databaseURL.path, &db) == SQLITE_OK {
                    print("Successfully created new database at \(databaseURL.path)")
                    createTables() // Create tables for the new database
                } else {
                    let errorMessage = String(cString: sqlite3_errmsg(db)!)
                    print("Failed to create and open new database: \(errorMessage)")
                    self.errorMessage = "Failed to connect to database."
                }
            } else {
                // Open the existing database
                if sqlite3_open(databaseURL.path, &db) == SQLITE_OK {
                    print("Successfully opened existing database at \(databaseURL.path)")
                } else {
                    let errorMessage = String(cString: sqlite3_errmsg(db)!)
                    print("Failed to open database: \(errorMessage)")
                    self.errorMessage = "Failed to connect to database."
                }
            }
        } catch {
            print("Failed to get documents directory: \(error)")
            self.errorMessage = "Failed to access database storage."
        }
    }
    
    private func createTables() {
        guard let db = db else { return }
        
        let createUsersTableString = """
        CREATE TABLE IF NOT EXISTS Users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL
        );
        """
        
        let createProfilesTableString = """
        CREATE TABLE IF NOT EXISTS Profiles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            firstName TEXT,
            lastName TEXT,
            email TEXT,
            birthDate TEXT,
            extraNapkins INTEGER,
            frequentNapkins INTEGER,
            imageData BLOB
        );
        """
        
        var createStatement: OpaquePointer?
        
        // Create Users table
        if sqlite3_prepare_v2(db, createUsersTableString, -1, &createStatement, nil) == SQLITE_OK {
            if sqlite3_step(createStatement) == SQLITE_DONE {
                print("Users table created successfully.")
            } else {
                print("Users table could not be created.")
            }
        } else {
            print("CREATE TABLE statement for Users could not be prepared.")
        }
        sqlite3_finalize(createStatement)
        
        // Create Profiles table
        if sqlite3_prepare_v2(db, createProfilesTableString, -1, &createStatement, nil) == SQLITE_OK {
            if sqlite3_step(createStatement) == SQLITE_DONE {
                print("Profiles table created successfully.")
            } else {
                print("Profiles table could not be created.")
            }
        } else {
            print("CREATE TABLE statement for Profiles could not be prepared.")
        }
        sqlite3_finalize(createStatement)
    }
    
    private func closeDatabase() {
        if db != nil {
            sqlite3_close(db)
            print("Database connection closed.")
        }
    }
    
    // MARK: - User Operations
    
    func createUser(username: String, email: String, password: String) -> Bool {
        guard let db = db else {
            self.errorMessage = "Database is not available."
            return false
        }
        
        // Hash the password
        guard let passwordHash = hashPassword(password) else {
            self.errorMessage = "Failed to hash password."
            return false
        }
        
        let insertStatementString = "INSERT INTO Users (username, email, password_hash) VALUES (?, ?, ?);"
        var insertStatement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK {
            sqlite3_bind_text(insertStatement, 1, username, -1, nil)
            sqlite3_bind_text(insertStatement, 2, email, -1, nil)
            sqlite3_bind_text(insertStatement, 3, passwordHash, -1, nil)
            
            if sqlite3_step(insertStatement) == SQLITE_DONE {
                print("Successfully inserted row.")
                // Automatically log in the user after successful sign up
                authenticateUser(username: username, password: password)
                return true
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db)!)
                print("Could not insert row. Error: \(errorMessage)")
                self.errorMessage = "Failed to create user. Error: \(errorMessage)"
                return false
            }
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db)!)
            print("INSERT statement could not be prepared. Error: \(errorMessage)")
            self.errorMessage = "Failed to create user."
            return false
        }
    }
    
    func authenticateUser(username: String, password: String) -> Bool {
        guard let db = db else {
            self.errorMessage = "Database is not available."
            return false
        }
        
        let queryStatementString = "SELECT password_hash FROM Users WHERE username = ?;"
        var queryStatement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {
            sqlite3_bind_text(queryStatement, 1, username, -1, nil)
            
            if sqlite3_step(queryStatement) == SQLITE_ROW {
                let passwordHash = String(cString: sqlite3_column_text(queryStatement, 0))
                
                if verifyPassword(password, passwordHash: passwordHash) {
                    print("User authenticated successfully.")
                    // Load the full user profile
                    currentUser = retrieveUserProfile(username: username)
                    isLoggedIn = true
                    sqlite3_finalize(queryStatement)
                    return true
                } else {
                    self.errorMessage = "Incorrect password."
                    sqlite3_finalize(queryStatement)
                    return false
                }
            } else {
                self.errorMessage = "Username not found."
                sqlite3_finalize(queryStatement)
                return false
            }
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db)!)
            print("SELECT statement could not be prepared. Error: \(errorMessage)")
            self.errorMessage = "Failed to login."
            return false
        }
    }
    
    func usernameExists(_ username: String) -> Bool {
        guard let db = db else { return false }
        let queryStatementString = "SELECT username FROM Users WHERE username = ?;"
        var queryStatement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {
            sqlite3_bind_text(queryStatement, 1, username, -1, nil)
            
            if sqlite3_step(queryStatement) == SQLITE_ROW {
                sqlite3_finalize(queryStatement)
                return true
            } else {
                sqlite3_finalize(queryStatement)
                return false
            }
        }
        return false
    }
    
    func emailExists(_ email: String) -> Bool {
        guard let db = db else { return false }
        let queryStatementString = "SELECT email FROM Users WHERE email = ?;"
        var queryStatement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {
            sqlite3_bind_text(queryStatement, 1, email, -1, nil)
            
            if sqlite3_step(queryStatement) == SQLITE_ROW {
                sqlite3_finalize(queryStatement)
                return true
            } else {
                sqlite3_finalize(queryStatement)
                return false
            }
        }
        return false
    }
    
    // MARK: - Password Hashing
    
    private func hashPassword(_ password: String) -> String? {
        guard let passwordData = password.data(using: .utf8) else { return nil }
        let hashedPassword = SHA256.hash(data: passwordData)
        return hashedPassword.compactMap { String(format: "%02x", $0) }.joined()
    }
    
    private func verifyPassword(_ password: String, passwordHash: String) -> Bool {
        return hashPassword(password) == passwordHash
    }
    
    // MARK: - User Profile Management
    
    func retrieveUserProfile(username: String) -> User? {
        guard let db = db else { return nil }
        
        let queryStatementString = "SELECT imageData, firstName, lastName, email, birthDate, extraNapkins, frequentNapkins FROM Profiles WHERE username = ?;"
        var queryStatement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, queryStatementString, -1, &queryStatement, nil) == SQLITE_OK {
            sqlite3_bind_text(queryStatement, 1, username, -1, nil)
            
            if sqlite3_step(queryStatement) == SQLITE_ROW {
                let user = User()
                
                // Retrieve the image data as a blob
                if let imageData = sqlite3_column_blob(queryStatement, 0) {
                    let imageSize = sqlite3_column_bytes(queryStatement, 0)
                    user.imageData = Data(bytes: imageData, count: Int(imageSize))
                }
                
                // Retrieve the text and integer data
                if let firstNameC = sqlite3_column_text(queryStatement, 1) { user.firstName = String(cString: firstNameC) }
                if let lastNameC = sqlite3_column_text(queryStatement, 2) { user.lastName = String(cString: lastNameC) }
                if let emailC = sqlite3_column_text(queryStatement, 3) { user.email = String(cString: emailC) }
                if let birthDateC = sqlite3_column_text(queryStatement, 4) {
                    if let date = ISO8601DateFormatter().date(from: String(cString: birthDateC)) {
                        user.birthDate = date
                    }
                }
                user.extraNapkins = sqlite3_column_int(queryStatement, 5) != 0
                user.frequentNapkins = sqlite3_column_int(queryStatement, 6) != 0
                
                sqlite3_finalize(queryStatement)
                return user
            } else {
                print("User profile not found. Creating a new profile for: \(username)")
                // If profile doesn't exist, create a new one with default values
                let newUser = User()
                newUser.username = username
                saveUserProfile(newUser) // Save the new profile
                
                sqlite3_finalize(queryStatement)
                return newUser
            }
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db)!)
            print("SELECT statement could not be prepared. Error: \(errorMessage)")
            return nil
        }
    }
    
    func saveUserProfile(_ user: User) {
        guard let db = db, let username = currentUser?.username else {
            print("Database or current user not available.")
            self.errorMessage = "Failed to save changes: no user logged in."
            return
        }
        
        let birthDateString = ISO8601DateFormatter().string(from: user.birthDate)
        
        let updateStatementString = "UPDATE Profiles SET firstName = ?, lastName = ?, email = ?, birthDate = ?, extraNapkins = ?, frequentNapkins = ?, imageData = ? WHERE username = ?;"
        var updateStatement: OpaquePointer?
        
        if sqlite3_prepare_v2(db, updateStatementString, -1, &updateStatement, nil) == SQLITE_OK {
            sqlite3_bind_text(updateStatement, 1, user.firstName, -1, nil)
            sqlite3_bind_text(updateStatement, 2, user.lastName, -1, nil)
            sqlite3_bind_text(updateStatement, 3, user.email, -1, nil)
            sqlite3_bind_text(updateStatement, 4, birthDateString, -1, nil)
            sqlite3_bind_int(updateStatement, 5, user.extraNapkins ? 1 : 0)
            sqlite3_bind_int(updateStatement, 6, user.frequentNapkins ? 1 : 0)
            
            if let imageData = user.imageData {
                imageData.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) -> Void in
                    sqlite3_bind_blob(updateStatement, 7, bytes.baseAddress, Int32(bytes.count), nil)
                }
            } else {
                sqlite3_bind_null(updateStatement, 7)
            }
            
            sqlite3_bind_text(updateStatement, 8, username, -1, nil)
            
            if sqlite3_step(updateStatement) == SQLITE_DONE {
                print("Successfully updated user profile.")
            } else {
                let errorMessage = String(cString: sqlite3_errmsg(db)!)
                print("Failed to update user profile. Error: \(errorMessage)")
                self.errorMessage = "Failed to save changes: \(errorMessage)"
            }
        } else {
            let errorMessage = String(cString: sqlite3_errmsg(db)!)
            print("UPDATE statement could not be prepared. Error: \(errorMessage)")
            self.errorMessage = "Failed to save changes."
        }
        
        sqlite3_finalize(updateStatement)
    }
    
    func logout() {
        isLoggedIn = false
        currentUser = nil
        print("User logged out.")
    }
    
    func clearError() {
        self.errorMessage = nil
    }
}
