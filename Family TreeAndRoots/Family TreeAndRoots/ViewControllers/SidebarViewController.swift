//
//  SidebarViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 26.11.2025.
//

import Cocoa

enum SidebarItem: String, CaseIterable {
  case people = "People"
  case families = "Families"
  case places = "Places"
  case events = "Events"
  case media = "Media"
  case reports = "Reports"
  
  var icon: NSImage? {
    switch self {
    case .people:
      return NSImage(systemSymbolName: "person.2.fill", accessibilityDescription: "People")
    case .families:
      return NSImage(systemSymbolName: "house.fill", accessibilityDescription: "Families")
    case .places:
      return NSImage(systemSymbolName: "map.fill", accessibilityDescription: "Places")
    case .events:
      return NSImage(systemSymbolName: "calendar", accessibilityDescription: "Events")
    case .media:
      return NSImage(systemSymbolName: "photo.fill", accessibilityDescription: "Media")
    case .reports:
      return NSImage(systemSymbolName: "doc.text.fill", accessibilityDescription: "Reports")
    }
  }
}

protocol SidebarDelegate: AnyObject {
  func sidebarDidSelectItem(_ item: SidebarItem)
}

class SidebarViewController: NSViewController {
  
  weak var delegate: SidebarDelegate?
  private var outlineView: NSOutlineView!
  private let items = SidebarItem.allCases
  
  override func loadView() {
    let scrollView = NSScrollView()
    scrollView.hasVerticalScroller = true
    scrollView.hasHorizontalScroller = false
    scrollView.autohidesScrollers = true
    
    outlineView = NSOutlineView()
    outlineView.style = .sourceList
    outlineView.floatsGroupRows = false
    outlineView.rowSizeStyle = .default
    outlineView.headerView = nil
    outlineView.dataSource = self
    outlineView.delegate = self
    
    let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("SidebarColumn"))
    column.width = 200
    outlineView.addTableColumn(column)
    outlineView.outlineTableColumn = column
    
    scrollView.documentView = outlineView
    self.view = scrollView
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    // Select first item by default after everything is loaded
    DispatchQueue.main.async { [weak self] in
      self?.outlineView.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false)
    }
  }
}

// MARK: - NSOutlineViewDataSource
extension SidebarViewController: NSOutlineViewDataSource {
  func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
    return item == nil ? items.count : 0
  }
  
  func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
    return items[index]
  }
  
  func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool {
    return false
  }
}

// MARK: - NSOutlineViewDelegate
extension SidebarViewController: NSOutlineViewDelegate {
  func outlineView(_ outlineView: NSOutlineView, viewFor tableColumn: NSTableColumn?, item: Any) -> NSView? {
    guard let sidebarItem = item as? SidebarItem else { return nil }
    
    let cellView = NSTableCellView()
    
    // Icon
    let imageView = NSImageView()
    imageView.image = sidebarItem.icon
    imageView.imageScaling = .scaleProportionallyDown
    imageView.translatesAutoresizingMaskIntoConstraints = false
    cellView.addSubview(imageView)
    cellView.imageView = imageView
    
    // Label
    let textField = NSTextField(labelWithString: sidebarItem.rawValue)
    textField.translatesAutoresizingMaskIntoConstraints = false
    cellView.addSubview(textField)
    cellView.textField = textField
    
    // Constraints
    NSLayoutConstraint.activate([
      imageView.leadingAnchor.constraint(equalTo: cellView.leadingAnchor, constant: 8),
      imageView.centerYAnchor.constraint(equalTo: cellView.centerYAnchor),
      imageView.widthAnchor.constraint(equalToConstant: 16),
      imageView.heightAnchor.constraint(equalToConstant: 16),
      
      textField.leadingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: 8),
      textField.centerYAnchor.constraint(equalTo: cellView.centerYAnchor),
      textField.trailingAnchor.constraint(equalTo: cellView.trailingAnchor, constant: -8)
    ])
    
    return cellView
  }
  
  func outlineViewSelectionDidChange(_ notification: Notification) {
    let selectedRow = outlineView.selectedRow
    guard selectedRow >= 0, selectedRow < items.count else { return }
    
    let selectedItem = items[selectedRow]
    delegate?.sidebarDidSelectItem(selectedItem)
  }
}
