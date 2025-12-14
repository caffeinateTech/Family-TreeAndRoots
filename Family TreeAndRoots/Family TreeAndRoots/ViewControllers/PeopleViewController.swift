//
//  PeopleViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 26.11.2025.
//

import Cocoa

class PeopleViewController: NSViewController {
  
  private var toolbar: NSToolbar!
  private var people: [Person] = [] {
    didSet {
      updateView()
    }
  }
  
  private var tableView: NSTableView!
  private var scrollView: NSScrollView!
  private var emptyStateView: NSView!
  
  override func loadView() {
    self.view = NSView()
    self.view.wantsLayer = true
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    setupToolbar()
    setupTableView()
    setupEmptyState()
    updateView()
  }
  
  private func setupToolbar() {
    toolbar = NSToolbar(identifier: "PeopleToolbar")
    toolbar.delegate = self
    toolbar.displayMode = .iconOnly
    
    // Set toolbar to the window when view appears
    DispatchQueue.main.async { [weak self] in
      self?.view.window?.toolbar = self?.toolbar
    }
  }
  
  private func setupTableView() {
    // Create scroll view
    scrollView = NSScrollView()
    scrollView.hasVerticalScroller = true
    scrollView.hasHorizontalScroller = false
    scrollView.autohidesScrollers = true
    scrollView.borderType = .noBorder
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scrollView)
    
    // Create table view
    tableView = NSTableView()
    tableView.style = .plain
    tableView.rowSizeStyle = .default
    tableView.rowHeight = 60
    tableView.headerView = nil
    tableView.dataSource = self
    tableView.delegate = self
    tableView.usesAlternatingRowBackgroundColors = false
    tableView.gridStyleMask = []
    tableView.selectionHighlightStyle = .regular
    tableView.allowsMultipleSelection = false
    
    // Add columns
    let photoColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("PhotoColumn"))
    photoColumn.width = 60
    photoColumn.minWidth = 60
    photoColumn.maxWidth = 60
    tableView.addTableColumn(photoColumn)
    
    let nameColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("NameColumn"))
    nameColumn.width = 200
    nameColumn.minWidth = 150
    tableView.addTableColumn(nameColumn)
    
    let locationColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("LocationColumn"))
    locationColumn.width = 200
    locationColumn.minWidth = 150
    tableView.addTableColumn(locationColumn)
    
    let contactColumn = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("ContactColumn"))
    contactColumn.width = 200
    contactColumn.minWidth = 150
    tableView.addTableColumn(contactColumn)
    
    scrollView.documentView = tableView
    
    // Layout
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: view.topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
  }
  
  private func setupEmptyState() {
    emptyStateView = NSView()
    emptyStateView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(emptyStateView)
    
    // Welcome message
    let welcomeLabel = NSTextField(labelWithString: "Welcome to Family TreeAndRoots")
    welcomeLabel.font = NSFont.systemFont(ofSize: 28, weight: .bold)
    welcomeLabel.textColor = .labelColor
    welcomeLabel.alignment = .center
    welcomeLabel.translatesAutoresizingMaskIntoConstraints = false
    emptyStateView.addSubview(welcomeLabel)
    
    // Subtitle
    let subtitle = NSTextField(labelWithString: "Start building your family tree")
    subtitle.font = NSFont.systemFont(ofSize: 16, weight: .regular)
    subtitle.textColor = .secondaryLabelColor
    subtitle.alignment = .center
    subtitle.translatesAutoresizingMaskIntoConstraints = false
    emptyStateView.addSubview(subtitle)
    
    // Add Person button
    let addButton = NSButton()
    addButton.title = "Add First Person"
    addButton.bezelStyle = .rounded
    addButton.contentTintColor = .controlAccentColor
    addButton.target = self
    addButton.action = #selector(addPersonClicked)
    addButton.translatesAutoresizingMaskIntoConstraints = false
    emptyStateView.addSubview(addButton)
    
    // Layout
    NSLayoutConstraint.activate([
      emptyStateView.topAnchor.constraint(equalTo: view.topAnchor),
      emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      emptyStateView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      
      welcomeLabel.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
      welcomeLabel.centerYAnchor.constraint(equalTo: emptyStateView.centerYAnchor, constant: -40),
      
      subtitle.topAnchor.constraint(equalTo: welcomeLabel.bottomAnchor, constant: 12),
      subtitle.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
      
      addButton.topAnchor.constraint(equalTo: subtitle.bottomAnchor, constant: 30),
      addButton.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
      addButton.widthAnchor.constraint(equalToConstant: 150)
    ])
  }
  
  private func updateView() {
    if people.isEmpty {
      scrollView.isHidden = true
      emptyStateView.isHidden = false
    } else {
      scrollView.isHidden = false
      emptyStateView.isHidden = true
      tableView.reloadData()
    }
  }
  
  @objc private func addPersonClicked() {
    let addPersonVC = AddPersonViewController()
    addPersonVC.delegate = self
    presentAsSheet(addPersonVC)
  }
  
  @objc private func showTreeView() {
    print("Show tree view")
  }
  
  @objc private func showListView() {
    print("Show list view")
  }
  
  @objc private func searchPeople() {
    print("Search people")
  }
  
  @objc private func showUserProfile() {
    let profileVC = UserProfileViewController()
    presentAsSheet(profileVC)
  }
  
  @objc private func signOut() {
    let alert = NSAlert()
    alert.messageText = "Sign Out"
    alert.informativeText = "Are you sure you want to sign out?"
    alert.alertStyle = .warning
    alert.addButton(withTitle: "Sign Out")
    alert.addButton(withTitle: "Cancel")
    
    let response = alert.runModal()
    if response == .alertFirstButtonReturn {
      // Perform sign out
      AuthenticationManager.shared.signOut()
      
      // Show welcome screen as overlay
      guard let window = view.window,
            let mainVC = window.contentViewController else { return }
      
      let welcomeVC = WelcomeViewController()
      welcomeVC.onAuthenticationComplete = { [weak mainVC] in
        // After re-authentication, show profile creation if needed
        if !AuthenticationManager.shared.hasOwnerProfile {
          let profileVC = CreateProfileViewController()
          profileVC.onProfileComplete = {
            mainVC?.dismiss(profileVC)
          }
          mainVC?.dismiss(welcomeVC)
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            mainVC?.presentAsSheet(profileVC)
          }
        } else {
          mainVC?.dismiss(welcomeVC)
        }
      }
      
      mainVC.presentAsSheet(welcomeVC)
      
      print("✓ Signed out successfully")
    }
  }
}

// MARK: - NSTableViewDataSource
extension PeopleViewController: NSTableViewDataSource {
  func numberOfRows(in tableView: NSTableView) -> Int {
    return people.count
  }
}

// MARK: - NSTableViewDelegate
extension PeopleViewController: NSTableViewDelegate {
  func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
    guard row < people.count else { return nil }
    let person = people[row]
    
    guard let columnIdentifier = tableColumn?.identifier else { return nil }
    
    switch columnIdentifier.rawValue {
    case "PhotoColumn":
      let cellView = NSTableCellView()
      
      let imageView = NSImageView()
      imageView.imageScaling = .scaleProportionallyUpOrDown
      imageView.wantsLayer = true
      imageView.layer?.cornerRadius = 20
      imageView.layer?.masksToBounds = true
      imageView.translatesAutoresizingMaskIntoConstraints = false
      
      if let photoURL = person.mainPhotoURL, let image = NSImage(contentsOf: photoURL) {
        imageView.image = image
      } else {
        // Default placeholder
        imageView.image = NSImage(systemSymbolName: "person.circle.fill", accessibilityDescription: "Person")
        imageView.contentTintColor = .secondaryLabelColor
      }
      
      cellView.addSubview(imageView)
      cellView.imageView = imageView
      
      NSLayoutConstraint.activate([
        imageView.centerXAnchor.constraint(equalTo: cellView.centerXAnchor),
        imageView.centerYAnchor.constraint(equalTo: cellView.centerYAnchor),
        imageView.widthAnchor.constraint(equalToConstant: 40),
        imageView.heightAnchor.constraint(equalToConstant: 40)
      ])
      
      return cellView
      
    case "NameColumn":
      let cellView = NSTableCellView()
      
      let textField = NSTextField(labelWithString: person.fullName)
      textField.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
      textField.lineBreakMode = .byTruncatingTail
      textField.translatesAutoresizingMaskIntoConstraints = false
      cellView.addSubview(textField)
      cellView.textField = textField
      
      NSLayoutConstraint.activate([
        textField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
        textField.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -8),
        textField.centerYAnchor.constraint(equalTo: cellView.centerYAnchor)
      ])
      
      return cellView
      
    case "LocationColumn":
      let cellView = NSTableCellView()
      
      var locationText = ""
      if !person.city.isEmpty && !person.country.isEmpty {
        locationText = "\(person.city), \(person.country)"
      } else if !person.city.isEmpty {
        locationText = person.city
      } else if !person.country.isEmpty {
        locationText = person.country
      } else {
        locationText = "—"
      }
      
      let textField = NSTextField(labelWithString: locationText)
      textField.font = NSFont.systemFont(ofSize: 12)
      textField.textColor = .secondaryLabelColor
      textField.lineBreakMode = .byTruncatingTail
      textField.translatesAutoresizingMaskIntoConstraints = false
      cellView.addSubview(textField)
      cellView.textField = textField
      
      NSLayoutConstraint.activate([
        textField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
        textField.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -8),
        textField.centerYAnchor.constraint(equalTo: cellView.centerYAnchor)
      ])
      
      return cellView
      
    case "ContactColumn":
      let cellView = NSTableCellView()
      
      let contactText = !person.email.isEmpty ? person.email : (!person.phoneNumber.isEmpty ? person.phoneNumber : "—")
      
      let textField = NSTextField(labelWithString: contactText)
      textField.font = NSFont.systemFont(ofSize: 12)
      textField.textColor = .secondaryLabelColor
      textField.lineBreakMode = .byTruncatingTail
      textField.translatesAutoresizingMaskIntoConstraints = false
      cellView.addSubview(textField)
      cellView.textField = textField
      
      NSLayoutConstraint.activate([
        textField.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
        textField.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -8),
        textField.centerYAnchor.constraint(equalTo: cellView.centerYAnchor)
      ])
      
      return cellView
      
    default:
      return nil
    }
  }
  
  func tableViewSelectionDidChange(_ notification: Notification) {
    let selectedRow = tableView.selectedRow
    if selectedRow >= 0 {
      let person = people[selectedRow]
      print("Selected: \(person.fullName)")
    }
  }
}

// MARK: - NSToolbarDelegate
extension PeopleViewController: NSToolbarDelegate {
  func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier, willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem? {
    
    switch itemIdentifier.rawValue {
    case "addPerson":
      let item = NSToolbarItem(itemIdentifier: itemIdentifier)
      item.label = "Add Person"
      item.paletteLabel = "Add Person"
      item.toolTip = "Add a new person to the family tree"
      item.image = NSImage(systemSymbolName: "person.badge.plus", accessibilityDescription: "Add Person")
      item.target = self
      item.action = #selector(addPersonClicked)
      return item
      
    case "treeView":
      let item = NSToolbarItem(itemIdentifier: itemIdentifier)
      item.label = "Tree View"
      item.paletteLabel = "Tree View"
      item.toolTip = "Show family tree visualization"
      item.image = NSImage(systemSymbolName: "tree", accessibilityDescription: "Tree View")
      item.target = self
      item.action = #selector(showTreeView)
      return item
      
    case "listView":
      let item = NSToolbarItem(itemIdentifier: itemIdentifier)
      item.label = "List View"
      item.paletteLabel = "List View"
      item.toolTip = "Show people as a list"
      item.image = NSImage(systemSymbolName: "list.bullet", accessibilityDescription: "List View")
      item.target = self
      item.action = #selector(showListView)
      return item
      
    case "search":
      let item = NSSearchToolbarItem(itemIdentifier: itemIdentifier)
      item.searchField.placeholderString = "Search people..."
      item.searchField.target = self
      item.searchField.action = #selector(searchPeople)
      return item
      
    case "userProfile":
      let item = NSToolbarItem(itemIdentifier: itemIdentifier)
      item.label = "Profile"
      item.paletteLabel = "User Profile"
      item.toolTip = "View and edit your profile"
      item.image = NSImage(systemSymbolName: "person.circle", accessibilityDescription: "Profile")
      item.target = self
      item.action = #selector(showUserProfile)
      return item
      
    case "signOut":
      let item = NSToolbarItem(itemIdentifier: itemIdentifier)
      item.label = "Sign Out"
      item.paletteLabel = "Sign Out"
      item.toolTip = "Sign out of your account"
      item.image = NSImage(systemSymbolName: "rectangle.portrait.and.arrow.right", accessibilityDescription: "Sign Out")
      item.target = self
      item.action = #selector(signOut)
      return item
      
    default:
      return nil
    }
  }
  
  func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
    return [
      NSToolbarItem.Identifier("addPerson"),
      .space,
      NSToolbarItem.Identifier("treeView"),
      NSToolbarItem.Identifier("listView"),
      .flexibleSpace,
      NSToolbarItem.Identifier("search"),
      .space,
      NSToolbarItem.Identifier("userProfile"),
      .space,
      NSToolbarItem.Identifier("signOut")
    ]
  }
  
  func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
    return toolbarDefaultItemIdentifiers(toolbar)
  }
}

// MARK: - AddPersonDelegate
extension PeopleViewController: AddPersonDelegate {
  func addPersonViewController(_ controller: AddPersonViewController, didCreatePerson person: Person) {
    people.append(person)
    print("✓ Person added: \(person.fullName)")
    print("  Total people: \(people.count)")
  }
}
