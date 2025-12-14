//
//  AuthenticationManager.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 05.12.2025.
//

import Foundation
import AuthenticationServices

class AuthenticationManager: NSObject {
  static let shared = AuthenticationManager()
  
  // MARK: - Properties
  private let keychainService = "com.familytreeandroots.auth"
  private let ownerKey = "com.familytreeandroots.owner"
  private let ownerPersonKey = "com.familytreeandroots.ownerPerson"
  
  var currentOwner: Owner? {
    get {
      guard let data = UserDefaults.standard.data(forKey: ownerKey) else { return nil }
      return try? JSONDecoder().decode(Owner.self, from: data)
    }
    set {
      if let owner = newValue {
        if let data = try? JSONEncoder().encode(owner) {
          UserDefaults.standard.set(data, forKey: ownerKey)
        }
      } else {
        UserDefaults.standard.removeObject(forKey: ownerKey)
      }
    }
  }
  
  var ownerPerson: Person? {
    get {
      guard let data = UserDefaults.standard.data(forKey: ownerPersonKey) else { return nil }
      return try? JSONDecoder().decode(Person.self, from: data)
    }
    set {
      if let person = newValue {
        if let data = try? JSONEncoder().encode(person) {
          UserDefaults.standard.set(data, forKey: ownerPersonKey)
        }
      } else {
        UserDefaults.standard.removeObject(forKey: ownerPersonKey)
      }
    }
  }
  
  var isAuthenticated: Bool {
    return getUserIdentifier() != nil
  }
  
  var hasOwnerProfile: Bool {
    return currentOwner != nil
  }
  
  private override init() {
    super.init()
  }
  
  // MARK: - Apple Sign In
  func signInWithApple(from viewController: NSViewController, completion: @escaping (Result<Owner, Error>) -> Void) {
    let provider = ASAuthorizationAppleIDProvider()
    let request = provider.createRequest()
    request.requestedScopes = [.fullName, .email]
    
    let controller = ASAuthorizationController(authorizationRequests: [request])
    controller.delegate = self
    controller.presentationContextProvider = viewController as? ASAuthorizationControllerPresentationContextProviding
    
    // Store completion handler
    self.signInCompletion = completion
    
    controller.performRequests()
  }
  
  private var signInCompletion: ((Result<Owner, Error>) -> Void)?
  
  // MARK: - Keychain Management
  private func saveUserIdentifier(_ identifier: String) {
    let data = Data(identifier.utf8)
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: keychainService,
      kSecAttrAccount as String: "userIdentifier",
      kSecValueData as String: data
    ]
    
    // Delete existing item
    SecItemDelete(query as CFDictionary)
    
    // Add new item
    SecItemAdd(query as CFDictionary, nil)
  }
  
  private func getUserIdentifier() -> String? {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: keychainService,
      kSecAttrAccount as String: "userIdentifier",
      kSecReturnData as String: true
    ]
    
    var result: AnyObject?
    let status = SecItemCopyMatching(query as CFDictionary, &result)
    
    guard status == errSecSuccess,
          let data = result as? Data,
          let identifier = String(data: data, encoding: .utf8) else {
      return nil
    }
    
    return identifier
  }
  
  private func deleteUserIdentifier() {
    let query: [String: Any] = [
      kSecClass as String: kSecClassGenericPassword,
      kSecAttrService as String: keychainService,
      kSecAttrAccount as String: "userIdentifier"
    ]
    
    SecItemDelete(query as CFDictionary)
  }
  
  // MARK: - Owner Management
  func createOwner(appleUserID: String, email: String?, fullName: String?) -> Owner {
    let owner = Owner(
      appleUserID: appleUserID,
      email: email,
      fullName: fullName
    )
    currentOwner = owner
    return owner
  }
  
  func updateOwnerProfile(personID: UUID) {
    guard var owner = currentOwner else { return }
    owner.linkToPerson(personID)
    currentOwner = owner
  }
  
  // MARK: - Sign Out
  func signOut() {
    // Only clear authentication - keep profile data
    deleteUserIdentifier()
    print("✓ Signed out (profile data preserved)")
  }
  
  // MARK: - Delete All Data
  func deleteAllUserData() {
    // Clear authentication
    deleteUserIdentifier()
    
    // Clear profile data
    currentOwner = nil
    ownerPerson = nil
    UserDefaults.standard.removeObject(forKey: ownerKey)
    UserDefaults.standard.removeObject(forKey: ownerPersonKey)
    
    print("🗑 All user data deleted")
  }
}

// MARK: - ASAuthorizationControllerDelegate
extension AuthenticationManager: ASAuthorizationControllerDelegate {
  func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
    guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
      signInCompletion?(.failure(NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid credential type"])))
      return
    }
    
    let userIdentifier = credential.user
    
    print("🍎 Apple Sign In Callback:")
    print("  - User ID: \(userIdentifier)")
    print("  - Email: \(credential.email ?? "nil")")
    print("  - Given Name: \(credential.fullName?.givenName ?? "nil")")
    print("  - Family Name: \(credential.fullName?.familyName ?? "nil")")
    print("  - Authorized Scopes: \(credential.authorizedScopes)")
    
    // Save to keychain
    saveUserIdentifier(userIdentifier)
    
    // Extract user info
    let email = credential.email
    var fullName: String?
    if let givenName = credential.fullName?.givenName,
       let familyName = credential.fullName?.familyName {
      fullName = "\(givenName) \(familyName)"
      print("  ✓ Constructed full name: \(fullName!)")
    } else {
      print("  ⚠️ No name components provided by Apple")
    }
    
    // Create owner
    let owner = createOwner(
      appleUserID: userIdentifier,
      email: email,
      fullName: fullName
    )
    
    print("  ✓ Owner created with: email=\(owner.email ?? "nil"), name=\(owner.fullName ?? "nil")")
    
    signInCompletion?(.success(owner))
    signInCompletion = nil
  }
  
  func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
    signInCompletion?(.failure(error))
    signInCompletion = nil
  }
}
