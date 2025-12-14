//
//  Person.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 02.12.2025.
//

import Foundation

/// Represents a person in the family tree
struct Person: Identifiable, Codable {
  // MARK: - Identification
  let id: UUID
  
  // MARK: - Basic Information
  var firstName: String
  var lastName: String
  var phoneNumber: String
  var email: String
  var city: String
  var country: String
  var address: String
  var dateOfBirth: String
  var isOwner: Bool

  // MARK: - Photo Management
  var mainPhotoURL: URL?
  var photoAlbum: [URL]
  
  // MARK: - Family Relationships
  var parentIDs: [UUID]
  var childrenIDs: [UUID]
  var spouseID: UUID?
  var siblingIDs: [UUID]
  
  // MARK: - Timestamps
  var createdAt: Date
  var updatedAt: Date
  
  // MARK: - Future iOS/Push Notification Features
  var deviceToken: String?
  var pushNotificationEnabled: Bool
  var lastSyncDate: Date?
  var notificationPreferences: [String: Bool]
  
  // MARK: - Computed Properties
  var fullName: String {
    return "\(firstName) \(lastName)"
  }
  
  var displayName: String {
    return fullName.isEmpty ? "Unknown Person" : fullName
  }
  
  // MARK: - Initializer
  init(
    id: UUID = UUID(),
    firstName: String = "",
    lastName: String = "",
    phoneNumber: String = "",
    email: String = "",
    city: String = "",
    country: String = "",
    address: String = "",
    dateOfBirth: String = "",
    isOwner: Bool = false,
    mainPhotoURL: URL? = nil,
    photoAlbum: [URL] = [],
    parentIDs: [UUID] = [],
    childrenIDs: [UUID] = [],
    spouseID: UUID? = nil,
    siblingIDs: [UUID] = [],
    createdAt: Date = Date(),
    updatedAt: Date = Date(),
    deviceToken: String? = nil,
    pushNotificationEnabled: Bool = false,
    lastSyncDate: Date? = nil,
    notificationPreferences: [String: Bool] = [:]
  ) {
    self.id = id
    self.firstName = firstName
    self.lastName = lastName
    self.phoneNumber = phoneNumber
    self.email = email
    self.city = city
    self.country = country
    self.address = address
    self.dateOfBirth = dateOfBirth
    self.isOwner = isOwner
    self.mainPhotoURL = mainPhotoURL
    self.photoAlbum = photoAlbum
    self.parentIDs = parentIDs
    self.childrenIDs = childrenIDs
    self.spouseID = spouseID
    self.siblingIDs = siblingIDs
    self.createdAt = createdAt
    self.updatedAt = updatedAt
    self.deviceToken = deviceToken
    self.pushNotificationEnabled = pushNotificationEnabled
    self.lastSyncDate = lastSyncDate
    self.notificationPreferences = notificationPreferences
  }
  
  // MARK: - Helper Methods
  mutating func updateTimestamp() {
    self.updatedAt = Date()
  }
  
  mutating func addPhoto(_ url: URL) {
    photoAlbum.append(url)
    updateTimestamp()
  }
  
  mutating func removePhoto(at index: Int) {
    guard index >= 0 && index < photoAlbum.count else { return }
    photoAlbum.remove(at: index)
    updateTimestamp()
  }
  
  // MARK: - Relationship Management
  mutating func addParent(_ id: UUID) {
    guard !parentIDs.contains(id) else { return }
    parentIDs.append(id)
    updateTimestamp()
  }
  
  mutating func addChild(_ id: UUID) {
    guard !childrenIDs.contains(id) else { return }
    childrenIDs.append(id)
    updateTimestamp()
  }
  
  mutating func setSpouse(_ id: UUID?) {
    spouseID = id
    updateTimestamp()
  }
  
  mutating func addSibling(_ id: UUID) {
    guard !siblingIDs.contains(id) else { return }
    siblingIDs.append(id)
    updateTimestamp()
  }
  
  mutating func removeParent(_ id: UUID) {
    parentIDs.removeAll { $0 == id }
    updateTimestamp()
  }
  
  mutating func removeChild(_ id: UUID) {
    childrenIDs.removeAll { $0 == id }
    updateTimestamp()
  }
  
  mutating func removeSibling(_ id: UUID) {
    siblingIDs.removeAll { $0 == id }
    updateTimestamp()
  }
}
