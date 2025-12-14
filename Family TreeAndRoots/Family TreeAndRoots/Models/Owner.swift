//
//  Owner.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 05.12.2025.
//

import Foundation

/// Represents the app owner/main user
struct Owner: Codable {
  let id: UUID
  let appleUserID: String
  var email: String?
  var fullName: String?
  var personID: UUID?  // Links to Person entry in family tree
  let createdAt: Date
  var updatedAt: Date
  
  init(
    id: UUID = UUID(),
    appleUserID: String,
    email: String? = nil,
    fullName: String? = nil,
    personID: UUID? = nil,
    createdAt: Date = Date(),
    updatedAt: Date = Date()
  ) {
    self.id = id
    self.appleUserID = appleUserID
    self.email = email
    self.fullName = fullName
    self.personID = personID
    self.createdAt = createdAt
    self.updatedAt = updatedAt
  }
  
  mutating func linkToPerson(_ personID: UUID) {
    self.personID = personID
    self.updatedAt = Date()
  }
}
