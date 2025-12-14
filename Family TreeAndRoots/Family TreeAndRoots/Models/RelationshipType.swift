//
//  RelationshipType.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 14.12.2025.
//

import Foundation

/// Defines the type of relationship between people in the family tree
enum RelationshipType: String, Codable, CaseIterable {
  case parent = "Parent"
  case child = "Child"
  case sibling = "Sibling"
  case spouse = "Spouse"
  case grandparent = "Grandparent"
  case grandchild = "Grandchild"
  case aunt = "Aunt/Uncle"
  case nieceNephew = "Niece/Nephew"
  case cousin = "Cousin"
  case other = "Other Relative"
  case unrelated = "Not Related"
  
  /// User-friendly display name
  var displayName: String {
    return self.rawValue
  }
  
  /// Returns all relationship types for dropdown menu
  static var allDisplayNames: [String] {
    return RelationshipType.allCases.map { $0.displayName }
  }
}
