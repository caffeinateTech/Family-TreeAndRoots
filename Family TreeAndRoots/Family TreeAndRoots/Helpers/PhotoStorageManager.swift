//
//  PhotoStorageManager.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 07.12.2025.
//

import Foundation
import AppKit

/// Manages permanent storage of photos for the app
class PhotoStorageManager {
  static let shared = PhotoStorageManager()
  
  private init() {
    createPhotoDirectoryIfNeeded()
  }
  
  // MARK: - Storage Location
  
  /// Returns the app's photo storage directory
  private var photoStorageDirectory: URL {
    let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
    let appDirectory = appSupport.appendingPathComponent("com.office.caffeinatetech.Family-TreeAndRoots")
    let photosDirectory = appDirectory.appendingPathComponent("Photos")
    return photosDirectory
  }
  
  /// Creates the photo storage directory if it doesn't exist
  private func createPhotoDirectoryIfNeeded() {
    try? FileManager.default.createDirectory(
      at: photoStorageDirectory,
      withIntermediateDirectories: true,
      attributes: nil
    )
  }
  
  // MARK: - Save Photo
  
  /// Saves a photo from a temporary URL to permanent storage
  /// - Parameter sourceURL: The original photo URL (e.g., from NSOpenPanel)
  /// - Returns: The permanent URL where the photo was saved, or nil if failed
  func savePhoto(from sourceURL: URL) -> URL? {
    // Generate unique filename
    let filename = UUID().uuidString + ".jpg"
    let destinationURL = photoStorageDirectory.appendingPathComponent(filename)
    
    // Load and save the image
    guard let image = NSImage(contentsOf: sourceURL) else {
      print("❌ Failed to load image from: \(sourceURL)")
      return nil
    }
    
    // Convert to JPEG data with maximum quality
    guard let tiffData = image.tiffRepresentation,
          let bitmapRep = NSBitmapImageRep(data: tiffData),
          let jpegData = bitmapRep.representation(using: .jpeg, properties: [.compressionFactor: 1.0]) else {
      print("❌ Failed to convert image to JPEG")
      return nil
    }
    
    // Write to disk
    do {
      try jpegData.write(to: destinationURL)
      print("✓ Photo saved to: \(destinationURL.lastPathComponent)")
      return destinationURL
    } catch {
      print("❌ Failed to save photo: \(error)")
      return nil
    }
  }
  
  /// Saves multiple photos and returns their permanent URLs
  /// - Parameter sourceURLs: Array of original photo URLs
  /// - Returns: Array of permanent URLs
  func savePhotos(from sourceURLs: [URL]) -> [URL] {
    return sourceURLs.compactMap { savePhoto(from: $0) }
  }
  
  // MARK: - Delete Photo
  
  /// Deletes a photo from permanent storage
  /// - Parameter photoURL: The permanent photo URL to delete
  func deletePhoto(at photoURL: URL) {
    try? FileManager.default.removeItem(at: photoURL)
    print("🗑 Deleted photo: \(photoURL.lastPathComponent)")
  }
  
  /// Deletes multiple photos
  /// - Parameter photoURLs: Array of photo URLs to delete
  func deletePhotos(at photoURLs: [URL]) {
    photoURLs.forEach { deletePhoto(at: $0) }
  }
  
  // MARK: - Cleanup
  
  /// Deletes all photos (use with caution!)
  func deleteAllPhotos() {
    try? FileManager.default.removeItem(at: photoStorageDirectory)
    createPhotoDirectoryIfNeeded()
    print("🗑 All photos deleted")
  }
}
