//
//  CreateProfileViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 05.12.2025.
//

import Cocoa

protocol CreateProfileDelegate: AnyObject {
  func createProfileViewController(_ controller: CreateProfileViewController, didCreateProfile person: Person)
}

class CreateProfileViewController: NSViewController {
  
  // MARK: - IBOutlets (Connect these in your XIB)
  @IBOutlet weak var mainPhotoImageView: NSImageView!
  @IBOutlet weak var firstNameField: NSTextField!
  @IBOutlet weak var lastNameField: NSTextField!
  @IBOutlet weak var phoneField: NSTextField!
  @IBOutlet weak var emailField: NSTextField!
  @IBOutlet weak var cityField: NSTextField!
  @IBOutlet weak var countryField: NSTextField!
  @IBOutlet weak var addressField: NSTextField!
  @IBOutlet weak var birthDatePicker: NSDatePicker!
  @IBOutlet weak var photoAlbumCollectionView: NSCollectionView!
  
  // MARK: - Properties
  weak var delegate: CreateProfileDelegate?
  var onProfileComplete: (() -> Void)?
  
  private var mainPhotoURL: URL?
  private var albumPhotoURLs: [URL] = []
  
  // MARK: - Lifecycle
  override func viewDidLoad() {
    super.viewDidLoad()
    
    setupUI()
    setupPhotoAlbumCollectionView()
    prefillOwnerInfo()
  }
  
  // MARK: - UI Setup
  private func setupUI() {
    // Set preferred window size
    preferredContentSize = NSSize(width: 600, height: 700)
    
    // Add placeholder text
    firstNameField?.placeholderString = "First Name"
    lastNameField?.placeholderString = "Last Name"
    phoneField?.placeholderString = "Phone Number"
    emailField?.placeholderString = "Email Address"
    cityField?.placeholderString = "City"
    countryField?.placeholderString = "Country"
    addressField?.placeholderString = "Address"
  }
  
  private func setupPhotoAlbumCollectionView() {
    guard let collectionView = photoAlbumCollectionView else { return }
    
    collectionView.dataSource = self
    collectionView.delegate = self
    collectionView.isSelectable = true
    collectionView.backgroundColors = [.clear]
    collectionView.register(
      PhotoAlbumItem.self,
      forItemWithIdentifier: NSUserInterfaceItemIdentifier("PhotoAlbumItem")
    )
    
    if let layout = collectionView.collectionViewLayout as? NSCollectionViewFlowLayout {
      layout.scrollDirection = .horizontal
      layout.itemSize = NSSize(width: 100, height: 100)
      layout.minimumInteritemSpacing = 8
      layout.minimumLineSpacing = 8
    }
  }
  
  private func prefillOwnerInfo() {
    // Try to pre-fill with Apple Sign In data (only available on first-ever sign-in)
    guard let owner = AuthenticationManager.shared.currentOwner else { return }
    
    // Note: Apple only provides name/email on the VERY FIRST authorization
    // If nil, user will fill in the form manually (which is normal)
    
    if let fullName = owner.fullName {
      let components = fullName.components(separatedBy: " ")
      if components.count >= 2 {
        firstNameField?.stringValue = components[0]
        lastNameField?.stringValue = components.dropFirst().joined(separator: " ")
      } else {
        firstNameField?.stringValue = fullName
      }
    }
    
    if let email = owner.email {
      emailField?.stringValue = email
    }
  }
  
  // MARK: - IBActions (Connect these in your XIB)
  @IBAction func selectMainPhoto(_ sender: Any) {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = false
    panel.canChooseFiles = true
    panel.allowedContentTypes = [.image]
    
    panel.begin { [weak self] response in
      guard response == .OK, let url = panel.url else { return }
      
      // Save photo to permanent storage
      if let permanentURL = PhotoStorageManager.shared.savePhoto(from: url) {
        self?.mainPhotoImageView?.image = NSImage(contentsOf: permanentURL)
        self?.mainPhotoURL = permanentURL
        print("✓ Main photo saved permanently")
      } else {
        print("❌ Failed to save main photo")
      }
    }
  }
  
  @IBAction func selectAlbumPhotos(_ sender: Any) {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = true
    panel.canChooseDirectories = false
    panel.canChooseFiles = true
    panel.allowedContentTypes = [.image]
    panel.message = "Select photos to add to your album"
    
    panel.begin { [weak self] response in
      guard response == .OK else { return }
      self?.addAlbumPhotos(urls: panel.urls)
    }
  }
  
  @IBAction func saveClicked(_ sender: Any) {
    // Validate required fields
    guard let firstName = firstNameField?.stringValue, !firstName.isEmpty else {
      showAlert(message: "Please enter your first name.")
      return
    }
    
    // Format date of birth
    let dateFormatter = DateFormatter()
    dateFormatter.dateStyle = .medium
    dateFormatter.timeStyle = .none
    let birthDateString = dateFormatter.string(from: birthDatePicker?.dateValue ?? Date())
    
    // Create owner's person profile
    let person = Person(
      firstName: firstNameField?.stringValue ?? "",
      lastName: lastNameField?.stringValue ?? "",
      phoneNumber: phoneField?.stringValue ?? "",
      email: emailField?.stringValue ?? "",
      city: cityField?.stringValue ?? "",
      country: countryField?.stringValue ?? "",
      address: addressField?.stringValue ?? "",
      dateOfBirth: birthDateString,
      isOwner: true,  // Mark as owner
      mainPhotoURL: mainPhotoURL,
      photoAlbum: albumPhotoURLs
    )
    
    // Save to AuthenticationManager
    AuthenticationManager.shared.ownerPerson = person
    
    // Link to owner
    AuthenticationManager.shared.updateOwnerProfile(personID: person.id)
    
    // Navigate to main app
    proceedToMainApp(with: person)
  }
  
  // MARK: - Helper Methods
  private func setMainPhoto(url: URL) {
    mainPhotoURL = url
    if let image = NSImage(contentsOf: url) {
      mainPhotoImageView?.image = image
    }
  }
  
  private func addAlbumPhotos(urls: [URL]) {
    albumPhotoURLs.append(contentsOf: urls)
    photoAlbumCollectionView?.reloadData()
  }
  
  private func showAlert(message: String) {
    let alert = NSAlert()
    alert.messageText = "Profile Creation"
    alert.informativeText = message
    alert.alertStyle = .warning
    alert.addButton(withTitle: "OK")
    alert.runModal()
  }
  
  private func proceedToMainApp(with ownerPerson: Person) {
    print("✓ Owner profile created: \(ownerPerson.fullName)")
    
    // Notify completion - AppDelegate will handle dismissal and window resize
    onProfileComplete?()
  }
}

// MARK: - NSCollectionViewDataSource
extension CreateProfileViewController: NSCollectionViewDataSource {
  func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
    return albumPhotoURLs.count
  }
  
  func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
    let item = collectionView.makeItem(
      withIdentifier: NSUserInterfaceItemIdentifier("PhotoAlbumItem"),
      for: indexPath
    ) as! PhotoAlbumItem
    
    let url = albumPhotoURLs[indexPath.item]
    item.imageURL = url
    
    return item
  }
}

// MARK: - NSCollectionViewDelegate
extension CreateProfileViewController: NSCollectionViewDelegate {
  // Can add selection handling here if needed
}
