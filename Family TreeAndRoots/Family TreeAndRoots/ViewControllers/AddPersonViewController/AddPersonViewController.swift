//
//  AddPersonViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 02.12.2025.
//

import Cocoa

protocol AddPersonDelegate: AnyObject {
  func addPersonViewController(_ controller: AddPersonViewController, didCreatePerson person: Person)
}

class AddPersonViewController: NSViewController {
  
  // MARK: - IBOutlets
  @IBOutlet weak var mainPhotoImageView: NSImageView!
  @IBOutlet weak var firstNameField: NSTextField!
  @IBOutlet weak var lastNameField: NSTextField!
  @IBOutlet weak var phoneField: NSTextField!
  @IBOutlet weak var emailField: NSTextField!
  @IBOutlet weak var cityField: NSTextField!
  @IBOutlet weak var countryField: NSTextField!
  @IBOutlet weak var birthDatePicker: NSDatePicker!
  @IBOutlet weak var addressField: NSTextField!
  @IBOutlet weak var photoAlbumCollectionView: NSCollectionView!
  @IBOutlet weak var relationshipPopUpButton: NSPopUpButton!
  
  // MARK: - Properties
  weak var delegate: AddPersonDelegate?
  
  private var mainPhotoURL: URL?
  private var albumPhotoURLs: [URL] = []
  private var selectedRelationship: RelationshipType = .other
  
  // MARK: - Lifecycle
  override func viewDidLoad() {
    super.viewDidLoad()
    
    setupPhotoAlbumCollectionView()
    setupUI()
  }
  
  // MARK: - UI Setup
  private func setupPhotoAlbumCollectionView() {
    photoAlbumCollectionView.dataSource = self
    photoAlbumCollectionView.delegate = self
    photoAlbumCollectionView.isSelectable = true
    photoAlbumCollectionView.backgroundColors = [.clear]
    photoAlbumCollectionView.register(
      PhotoAlbumItem.self,
      forItemWithIdentifier: NSUserInterfaceItemIdentifier("PhotoAlbumItem")
    )
    
    // Configure flow layout
    if let layout = photoAlbumCollectionView.collectionViewLayout as? NSCollectionViewFlowLayout {
      layout.scrollDirection = .horizontal
      layout.itemSize = NSSize(width: 100, height: 100)
      layout.minimumInteritemSpacing = 8
      layout.minimumLineSpacing = 8
    }
  }
  
  private func setupUI() {
    // Set preferred window size
    preferredContentSize = NSSize(width: 700, height: 750)
    
    // Configure placeholder strings
    firstNameField?.placeholderString = "First Name"
    lastNameField?.placeholderString = "Last Name"
    phoneField?.placeholderString = "Phone Number"
    emailField?.placeholderString = "Email Address"
    cityField?.placeholderString = "City"
    countryField?.placeholderString = "Country"
    addressField?.placeholderString = "Full Address"
    
    setupRelationshipDropdown()
  }
  
  private func setupRelationshipDropdown() {
    // Clear existing items
    relationshipPopUpButton?.removeAllItems()
    
    // Add all relationship types
    relationshipPopUpButton?.addItems(withTitles: RelationshipType.allDisplayNames)
    
    // Select "Other Relative" by default
    if let index = RelationshipType.allCases.firstIndex(of: .other) {
      relationshipPopUpButton?.selectItem(at: index)
    }
    
    // Set action
    relationshipPopUpButton?.target = self
    relationshipPopUpButton?.action = #selector(relationshipChanged(_:))
  }
  
  @objc private func relationshipChanged(_ sender: NSPopUpButton) {
    let index = sender.indexOfSelectedItem
    if index >= 0 && index < RelationshipType.allCases.count {
      selectedRelationship = RelationshipType.allCases[index]
      print("📋 Selected relationship: \(selectedRelationship.displayName)")
    }
  }
  
  // MARK: - Actions (Add these as IBActions in your XIB)
  @IBAction func selectMainPhoto(_ sender: Any) {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = false
    panel.canChooseDirectories = false
    panel.canChooseFiles = true
    panel.allowedContentTypes = [.image]
    panel.message = "Select a profile photo"
    
    panel.begin { [weak self] response in
      guard response == .OK, let url = panel.url else { return }
      self?.setMainPhoto(url: url)
    }
  }
  
  @IBAction func selectAlbumPhotos(_ sender: Any) {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = true
    panel.canChooseDirectories = false
    panel.canChooseFiles = true
    panel.allowedContentTypes = [.image]
    panel.message = "Select photos to add to the album"
    
    panel.begin { [weak self] response in
      guard response == .OK else { return }
      self?.addAlbumPhotos(urls: panel.urls)
    }
  }
  
  @IBAction func cancelClicked(_ sender: Any) {
    dismiss(self)
  }
  
  @IBAction func saveClicked(_ sender: Any) {
    // Validate required fields
    guard !firstNameField.stringValue.isEmpty || !lastNameField.stringValue.isEmpty else {
      showAlert(message: "Please enter at least a first or last name.")
      return
    }
    
    // Format date of birth to string
    let dateFormatter = DateFormatter()
    dateFormatter.dateStyle = .medium
    dateFormatter.timeStyle = .none
    let birthDateString = dateFormatter.string(from: birthDatePicker.dateValue)
    
    // Create person
    let person = Person(
      firstName: firstNameField.stringValue,
      lastName: lastNameField.stringValue,
      phoneNumber: phoneField.stringValue,
      email: emailField.stringValue,
      city: cityField.stringValue,
      country: countryField.stringValue,
      address: addressField.stringValue,
      dateOfBirth: birthDateString,
      mainPhotoURL: mainPhotoURL,
      photoAlbum: albumPhotoURLs
    )
    
    // Note: selectedRelationship will be used when linking this person to the family tree
    // For now, just creating the person record
    print("📋 Creating person with relationship type: \(selectedRelationship.displayName)")
    
    delegate?.addPersonViewController(self, didCreatePerson: person)
    dismiss(self)
  }
  
  // MARK: - Helper Methods
  private func setMainPhoto(url: URL) {
    mainPhotoURL = url
    if let image = NSImage(contentsOf: url) {
      mainPhotoImageView.image = image
    }
  }
  
  private func addAlbumPhotos(urls: [URL]) {
    albumPhotoURLs.append(contentsOf: urls)
    photoAlbumCollectionView.reloadData()
  }
  
  private func showAlert(message: String) {
    let alert = NSAlert()
    alert.messageText = "Validation Error"
    alert.informativeText = message
    alert.alertStyle = .warning
    alert.addButton(withTitle: "OK")
    alert.runModal()
  }
}

// MARK: - NSCollectionViewDataSource
extension AddPersonViewController: NSCollectionViewDataSource {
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
extension AddPersonViewController: NSCollectionViewDelegate {
  // Can add selection handling here if needed
}

// MARK: - PhotoAlbumItem
class PhotoAlbumItem: NSCollectionViewItem {
  
  var imageURL: URL? {
    didSet {
      updateImage()
    }
  }
  
  override func loadView() {
    self.view = NSView()
    self.view.wantsLayer = true
    self.view.layer?.cornerRadius = 8
    self.view.layer?.masksToBounds = true
    self.view.layer?.borderWidth = 1
    self.view.layer?.borderColor = NSColor.separatorColor.cgColor
    
    let imageView = NSImageView()
    imageView.imageScaling = .scaleProportionallyUpOrDown
    imageView.translatesAutoresizingMaskIntoConstraints = false
    self.view.addSubview(imageView)
    self.imageView = imageView
    
    NSLayoutConstraint.activate([
      imageView.topAnchor.constraint(equalTo: view.topAnchor),
      imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
  }
  
  private func updateImage() {
    guard let url = imageURL, let image = NSImage(contentsOf: url) else {
      imageView?.image = nil
      return
    }
    imageView?.image = image
  }
}
