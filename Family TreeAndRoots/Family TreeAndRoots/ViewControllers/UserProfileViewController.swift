//
//  UserProfileViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 06.12.2025.
//

import Cocoa

class UserProfileViewController: NSViewController {
  
  // MARK: - UI Elements
  private var scrollView: NSScrollView!
  private var contentView: NSView!
  
  private var profileImageView: NSImageView!
  private var nameLabel: NSTextField!
  private var emailLabel: NSTextField!
  private var locationLabel: NSTextField!
  private var birthDateLabel: NSTextField!
  
  private var photoCollectionView: NSCollectionView!
  private var photoScrollView: NSScrollView!
  
  // MARK: - Data
  private var ownerPerson: Person?
  private var originalOwnerPerson: Person? // Backup for discard
  private var photoURLs: [URL] = []
  private var originalPhotoURLs: [URL] = [] // Backup for discard
  private var hasUnsavedChanges = false
  
  // MARK: - Lifecycle
  override func loadView() {
    self.view = NSView()
    self.view.wantsLayer = true
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    loadOwnerData()
    setupUI()
    populateData()
  }
  
  // MARK: - Data Loading
  private func loadOwnerData() {
    guard let owner = AuthenticationManager.shared.currentOwner,
          let personID = owner.personID else {
      print("⚠️ No owner person found")
      return
    }
    
    // TODO: Load person from persistent storage
    // For now, we'll create a placeholder
    // In a real implementation, you'd load this from Core Data or your data manager
    print("Owner person ID: \(personID)")
  }
  
  // MARK: - UI Setup
  private func setupUI() {
    preferredContentSize = NSSize(width: 700, height: 800)
    
    // Scroll view
    scrollView = NSScrollView()
    scrollView.hasVerticalScroller = true
    scrollView.hasHorizontalScroller = false
    scrollView.autohidesScrollers = true
    scrollView.borderType = .noBorder
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scrollView)
    
    // Content view
    contentView = NSView()
    contentView.translatesAutoresizingMaskIntoConstraints = false
    scrollView.documentView = contentView
    
    // Header
    let headerLabel = NSTextField(labelWithString: "My Profile")
    headerLabel.font = NSFont.systemFont(ofSize: 24, weight: .bold)
    headerLabel.alignment = .center
    headerLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(headerLabel)
    
    // Profile Image
    let imageContainer = NSView()
    imageContainer.wantsLayer = true
    imageContainer.layer?.cornerRadius = 75
    imageContainer.layer?.masksToBounds = true
    imageContainer.layer?.borderWidth = 3
    imageContainer.layer?.borderColor = NSColor.separatorColor.cgColor
    imageContainer.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(imageContainer)
    
    profileImageView = NSImageView()
    profileImageView.imageScaling = .scaleProportionallyUpOrDown
    profileImageView.image = NSImage(systemSymbolName: "person.circle.fill", accessibilityDescription: "Profile")
    profileImageView.contentTintColor = .secondaryLabelColor
    profileImageView.translatesAutoresizingMaskIntoConstraints = false
    imageContainer.addSubview(profileImageView)
    
    // Change Photo Button
    let changePhotoButton = NSButton()
    changePhotoButton.title = "Change Photo"
    changePhotoButton.bezelStyle = .rounded
    changePhotoButton.target = self
    changePhotoButton.action = #selector(changePhotoClicked)
    changePhotoButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(changePhotoButton)
    
    // Name
    nameLabel = NSTextField(labelWithString: "Name")
    nameLabel.font = NSFont.systemFont(ofSize: 20, weight: .semibold)
    nameLabel.alignment = .center
    nameLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(nameLabel)
    
    // Email
    emailLabel = NSTextField(labelWithString: "email@example.com")
    emailLabel.font = NSFont.systemFont(ofSize: 14)
    emailLabel.textColor = .secondaryLabelColor
    emailLabel.alignment = .center
    emailLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(emailLabel)
    
    // Divider
    let divider1 = NSBox()
    divider1.boxType = .separator
    divider1.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(divider1)
    
    // Info section
    let infoLabel = NSTextField(labelWithString: "Personal Information")
    infoLabel.font = NSFont.systemFont(ofSize: 16, weight: .semibold)
    infoLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(infoLabel)
    
    locationLabel = NSTextField(labelWithString: "Location: —")
    locationLabel.font = NSFont.systemFont(ofSize: 13)
    locationLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(locationLabel)
    
    birthDateLabel = NSTextField(labelWithString: "Birth Date: —")
    birthDateLabel.font = NSFont.systemFont(ofSize: 13)
    birthDateLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(birthDateLabel)
    
    // Edit Details Button
    let editButton = NSButton()
    editButton.title = "Edit Details"
    editButton.bezelStyle = .rounded
    editButton.target = self
    editButton.action = #selector(editDetailsClicked)
    editButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(editButton)
    
    // Divider
    let divider2 = NSBox()
    divider2.boxType = .separator
    divider2.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(divider2)
    
    // Photo Library section
    let libraryLabel = NSTextField(labelWithString: "Photo Library")
    libraryLabel.font = NSFont.systemFont(ofSize: 16, weight: .semibold)
    libraryLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(libraryLabel)
    
    // Photo Collection View
    photoScrollView = NSScrollView()
    photoScrollView.hasHorizontalScroller = false
    photoScrollView.hasVerticalScroller = true
    photoScrollView.autohidesScrollers = true
    photoScrollView.borderType = .lineBorder
    photoScrollView.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(photoScrollView)
    
    photoCollectionView = NSCollectionView()
    photoCollectionView.backgroundColors = [.clear]
    photoCollectionView.dataSource = self
    photoCollectionView.delegate = self
    photoCollectionView.isSelectable = true
    photoCollectionView.register(
      PhotoAlbumItem.self,
      forItemWithIdentifier: NSUserInterfaceItemIdentifier("PhotoAlbumItem")
    )
    
    let flowLayout = NSCollectionViewFlowLayout()
    flowLayout.itemSize = NSSize(width: 120, height: 120)
    flowLayout.minimumInteritemSpacing = 12
    flowLayout.minimumLineSpacing = 12
    flowLayout.sectionInset = NSEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
    photoCollectionView.collectionViewLayout = flowLayout
    
    photoScrollView.documentView = photoCollectionView
    
    // Photo buttons
    let addPhotoButton = NSButton()
    addPhotoButton.title = "Add Photos"
    addPhotoButton.image = NSImage(systemSymbolName: "plus", accessibilityDescription: "Add")
    addPhotoButton.imagePosition = .imageLeading
    addPhotoButton.bezelStyle = .rounded
    addPhotoButton.target = self
    addPhotoButton.action = #selector(addPhotosClicked)
    addPhotoButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(addPhotoButton)
    
    let removePhotoButton = NSButton()
    removePhotoButton.title = "Remove Selected"
    removePhotoButton.bezelStyle = .rounded
    removePhotoButton.target = self
    removePhotoButton.action = #selector(removePhotoClicked)
    removePhotoButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(removePhotoButton)
    
    // Divider
    let divider3 = NSBox()
    divider3.boxType = .separator
    divider3.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(divider3)
    
    // Account actions
    let accountLabel = NSTextField(labelWithString: "Account")
    accountLabel.font = NSFont.systemFont(ofSize: 16, weight: .semibold)
    accountLabel.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(accountLabel)
    
    let signOutButton = NSButton()
    signOutButton.title = "Sign Out"
    signOutButton.bezelStyle = .rounded
    signOutButton.target = self
    signOutButton.action = #selector(signOutClicked)
    signOutButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(signOutButton)
    
    let deleteButton = NSButton()
    deleteButton.title = "Delete Profile"
    deleteButton.bezelStyle = .rounded
    deleteButton.contentTintColor = .systemRed
    deleteButton.target = self
    deleteButton.action = #selector(deleteProfileClicked)
    deleteButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(deleteButton)
    
    // Save/Discard buttons
    let saveButton = NSButton()
    saveButton.title = "Save Changes"
    saveButton.bezelStyle = .rounded
    saveButton.contentTintColor = .controlAccentColor
    saveButton.keyEquivalent = "\r" // Enter key
    saveButton.target = self
    saveButton.action = #selector(saveChanges)
    saveButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(saveButton)
    
    let discardButton = NSButton()
    discardButton.title = "Cancel"
    discardButton.bezelStyle = .rounded
    discardButton.keyEquivalent = "\u{1b}" // Escape key
    discardButton.target = self
    discardButton.action = #selector(discardChanges)
    discardButton.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(discardButton)
    
    // Layout
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: view.topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      
      contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
      contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
      contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
      contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
      contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
      
      headerLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 24),
      headerLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      
      imageContainer.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 24),
      imageContainer.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      imageContainer.widthAnchor.constraint(equalToConstant: 150),
      imageContainer.heightAnchor.constraint(equalToConstant: 150),
      
      profileImageView.topAnchor.constraint(equalTo: imageContainer.topAnchor),
      profileImageView.leadingAnchor.constraint(equalTo: imageContainer.leadingAnchor),
      profileImageView.trailingAnchor.constraint(equalTo: imageContainer.trailingAnchor),
      profileImageView.bottomAnchor.constraint(equalTo: imageContainer.bottomAnchor),
      
      changePhotoButton.topAnchor.constraint(equalTo: imageContainer.bottomAnchor, constant: 12),
      changePhotoButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      
      nameLabel.topAnchor.constraint(equalTo: changePhotoButton.bottomAnchor, constant: 16),
      nameLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      
      emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
      emailLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      
      divider1.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 24),
      divider1.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      divider1.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
      
      infoLabel.topAnchor.constraint(equalTo: divider1.bottomAnchor, constant: 20),
      infoLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      locationLabel.topAnchor.constraint(equalTo: infoLabel.bottomAnchor, constant: 8),
      locationLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      birthDateLabel.topAnchor.constraint(equalTo: locationLabel.bottomAnchor, constant: 4),
      birthDateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      editButton.topAnchor.constraint(equalTo: birthDateLabel.bottomAnchor, constant: 12),
      editButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      divider2.topAnchor.constraint(equalTo: editButton.bottomAnchor, constant: 20),
      divider2.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      divider2.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
      
      libraryLabel.topAnchor.constraint(equalTo: divider2.bottomAnchor, constant: 20),
      libraryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      photoScrollView.topAnchor.constraint(equalTo: libraryLabel.bottomAnchor, constant: 12),
      photoScrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      photoScrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
      photoScrollView.heightAnchor.constraint(equalToConstant: 160),
      
      addPhotoButton.topAnchor.constraint(equalTo: photoScrollView.bottomAnchor, constant: 12),
      addPhotoButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      removePhotoButton.topAnchor.constraint(equalTo: photoScrollView.bottomAnchor, constant: 12),
      removePhotoButton.leadingAnchor.constraint(equalTo: addPhotoButton.trailingAnchor, constant: 12),
      
      divider3.topAnchor.constraint(equalTo: addPhotoButton.bottomAnchor, constant: 20),
      divider3.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      divider3.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -40),
      
      accountLabel.topAnchor.constraint(equalTo: divider3.bottomAnchor, constant: 20),
      accountLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      signOutButton.topAnchor.constraint(equalTo: accountLabel.bottomAnchor, constant: 12),
      signOutButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      deleteButton.topAnchor.constraint(equalTo: signOutButton.bottomAnchor, constant: 8),
      deleteButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 40),
      
      saveButton.topAnchor.constraint(equalTo: deleteButton.bottomAnchor, constant: 32),
      saveButton.trailingAnchor.constraint(equalTo: contentView.centerXAnchor, constant: -6),
      saveButton.widthAnchor.constraint(equalToConstant: 140),
      
      discardButton.topAnchor.constraint(equalTo: deleteButton.bottomAnchor, constant: 32),
      discardButton.leadingAnchor.constraint(equalTo: contentView.centerXAnchor, constant: 6),
      discardButton.widthAnchor.constraint(equalToConstant: 140),
      discardButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
    ])
  }
  
  // MARK: - Data Population
  private func populateData() {
    guard let owner = AuthenticationManager.shared.currentOwner else { return }
    
    // Load the Person object if it exists
    if let person = AuthenticationManager.shared.ownerPerson {
      ownerPerson = person
      originalOwnerPerson = person // Backup for discard
      
      // Name
      nameLabel.stringValue = person.fullName
      
      // Email
      if !person.email.isEmpty {
        emailLabel.stringValue = person.email
      } else if let email = owner.email {
        emailLabel.stringValue = email
      } else {
        emailLabel.stringValue = "No email"
      }
      
      // Location
      if !person.city.isEmpty && !person.country.isEmpty {
        locationLabel.stringValue = "Location: \(person.city), \(person.country)"
      } else if !person.city.isEmpty {
        locationLabel.stringValue = "Location: \(person.city)"
      } else if !person.country.isEmpty {
        locationLabel.stringValue = "Location: \(person.country)"
      } else {
        locationLabel.stringValue = "Location: —"
      }
      
      // Birth Date
      if !person.dateOfBirth.isEmpty {
        birthDateLabel.stringValue = "Birth Date: \(person.dateOfBirth)"
      } else {
        birthDateLabel.stringValue = "Birth Date: —"
      }
      
      // Profile Photo
      if let photoURL = person.mainPhotoURL, let image = NSImage(contentsOf: photoURL) {
        profileImageView.image = image
      }
      
      // Photo Album
      photoURLs = person.photoAlbum
      originalPhotoURLs = person.photoAlbum // Backup for discard
    } else {
      // Fallback to owner data only
      if let fullName = owner.fullName, !fullName.isEmpty {
        nameLabel.stringValue = fullName
      } else {
        nameLabel.stringValue = "User"
      }
      
      if let email = owner.email, !email.isEmpty {
        emailLabel.stringValue = email
      } else {
        emailLabel.stringValue = "No email"
      }
      
      locationLabel.stringValue = "Location: —"
      birthDateLabel.stringValue = "Birth Date: —"
    }
    
    photoCollectionView.reloadData()
    hasUnsavedChanges = false
  }
  
  // MARK: - Actions
  @objc private func changePhotoClicked() {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = false
    panel.canChooseFiles = true
    panel.allowedContentTypes = [.image]
    panel.message = "Select a new profile photo"
    
    panel.begin { [weak self] response in
      guard response == .OK, let url = panel.url else { return }
      
      // Save photo to permanent storage
      if let permanentURL = PhotoStorageManager.shared.savePhoto(from: url),
         let image = NSImage(contentsOf: permanentURL) {
        self?.profileImageView.image = image
        
        // Update temporary state (don't save yet)
        if var person = self?.ownerPerson {
          person.mainPhotoURL = permanentURL
          self?.ownerPerson = person
          self?.hasUnsavedChanges = true
        }
      }
    }
  }
  
  @objc private func editDetailsClicked() {
    // TODO: Show edit form (could reuse AddPersonViewController in edit mode)
    let alert = NSAlert()
    alert.messageText = "Edit Details"
    alert.informativeText = "Edit functionality will be implemented with data persistence"
    alert.alertStyle = .informational
    alert.addButton(withTitle: "OK")
    alert.runModal()
  }
  
  @objc private func addPhotosClicked() {
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = true
    panel.canChooseFiles = true
    panel.allowedContentTypes = [.image]
    panel.message = "Select photos to add"
    
    panel.begin { [weak self] response in
      guard response == .OK else { return }
      
      // Save photos to permanent storage
      let permanentURLs = PhotoStorageManager.shared.savePhotos(from: panel.urls)
      self?.photoURLs.append(contentsOf: permanentURLs)
      self?.photoCollectionView.reloadData()
      self?.hasUnsavedChanges = true
    }
  }
  
  @objc private func removePhotoClicked() {
    let selected = photoCollectionView.selectionIndexPaths
    guard !selected.isEmpty else {
      let alert = NSAlert()
      alert.messageText = "No Selection"
      alert.informativeText = "Please select photos to remove"
      alert.alertStyle = .informational
      alert.addButton(withTitle: "OK")
      alert.runModal()
      return
    }
    
    // Remove in reverse order to maintain indices
    let indices = selected.map { $0.item }.sorted().reversed()
    for index in indices {
      photoURLs.remove(at: index)
    }
    photoCollectionView.reloadData()
    hasUnsavedChanges = true
  }
  
  @objc private func signOutClicked() {
    let alert = NSAlert()
    alert.messageText = "Sign Out"
    alert.informativeText = "Are you sure you want to sign out?"
    alert.alertStyle = .warning
    alert.addButton(withTitle: "Sign Out")
    alert.addButton(withTitle: "Cancel")
    
    let response = alert.runModal()
    if response == .alertFirstButtonReturn {
      AuthenticationManager.shared.signOut()
      
      // Dismiss this sheet and show welcome
      dismiss(self)
      
      // Navigate to welcome screen
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        guard let window = NSApplication.shared.windows.first,
              let mainVC = window.contentViewController else { return }
        
        let welcomeVC = WelcomeViewController()
        welcomeVC.onAuthenticationComplete = {
          mainVC.dismiss(welcomeVC)
        }
        mainVC.presentAsSheet(welcomeVC)
      }
    }
  }
  
  @objc private func deleteProfileClicked() {
    let alert = NSAlert()
    alert.messageText = "Delete Profile"
    alert.informativeText = "This will permanently delete your profile and all data. Are you sure?"
    alert.alertStyle = .critical
    alert.addButton(withTitle: "Delete")
    alert.addButton(withTitle: "Cancel")
    
    let response = alert.runModal()
    if response == .alertFirstButtonReturn {
      // Delete all user photos first
      if let person = ownerPerson {
        // Delete main photo
        if let mainPhotoURL = person.mainPhotoURL {
          PhotoStorageManager.shared.deletePhoto(at: mainPhotoURL)
        }
        
        // Delete album photos
        PhotoStorageManager.shared.deletePhotos(at: person.photoAlbum)
        
        print("🗑 Deleted user profile photos")
      }
      
      // Delete all user data (authentication + profile)
      AuthenticationManager.shared.deleteAllUserData()
      
      dismiss(self)
      
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        guard let window = NSApplication.shared.windows.first,
              let mainVC = window.contentViewController else { return }
        
        let welcomeVC = WelcomeViewController()
        welcomeVC.onAuthenticationComplete = {
          mainVC.dismiss(welcomeVC)
        }
        mainVC.presentAsSheet(welcomeVC)
      }
    }
  }
  
  @objc private func saveChanges() {
    // Save all changes to AuthenticationManager
    if var person = ownerPerson {
      person.photoAlbum = photoURLs
      AuthenticationManager.shared.ownerPerson = person
    }
    
    hasUnsavedChanges = false
    dismiss(self)
  }
  
  @objc private func discardChanges() {
    if hasUnsavedChanges {
      let alert = NSAlert()
      alert.messageText = "Discard Changes?"
      alert.informativeText = "You have unsaved changes. Are you sure you want to discard them?"
      alert.alertStyle = .warning
      alert.addButton(withTitle: "Discard")
      alert.addButton(withTitle: "Cancel")
      
      let response = alert.runModal()
      if response == .alertFirstButtonReturn {
        // Restore original state
        if let original = originalOwnerPerson {
          ownerPerson = original
          if let photoURL = original.mainPhotoURL, let image = NSImage(contentsOf: photoURL) {
            profileImageView.image = image
          }
        }
        photoURLs = originalPhotoURLs
        photoCollectionView.reloadData()
        
        hasUnsavedChanges = false
        dismiss(self)
      }
    } else {
      // No changes, just close
      dismiss(self)
    }
  }
}

// MARK: - NSCollectionViewDataSource
extension UserProfileViewController: NSCollectionViewDataSource {
  func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
    return photoURLs.count
  }
  
  func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
    let item = collectionView.makeItem(
      withIdentifier: NSUserInterfaceItemIdentifier("PhotoAlbumItem"),
      for: indexPath
    ) as! PhotoAlbumItem
    
    item.imageURL = photoURLs[indexPath.item]
    return item
  }
}

// MARK: - NSCollectionViewDelegate
extension UserProfileViewController: NSCollectionViewDelegate {
  func collectionView(_ collectionView: NSCollectionView, didSelectItemsAt indexPaths: Set<IndexPath>) {
    // Selection handled for removal
  }
}
