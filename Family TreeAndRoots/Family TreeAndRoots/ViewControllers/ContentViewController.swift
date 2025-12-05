//
//  ContentViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 26.11.2025.
//

import Cocoa

class ContentViewController: NSViewController {
  
  private var currentViewController: NSViewController?
  private let containerView = NSView()
  
  override func loadView() {
    self.view = containerView
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    // Show default content (People view)
    showContent(for: .people)
  }
  
  func showContent(for item: SidebarItem) {
    // Remove current view controller
    currentViewController?.removeFromParent()
    currentViewController?.view.removeFromSuperview()
    
    // Create new view controller based on selection
    let newViewController: NSViewController
    
    switch item {
    case .people:
      newViewController = PeopleViewController()
    case .families:
      newViewController = PlaceholderViewController(title: "Families", icon: "house.fill")
    case .places:
      newViewController = PlaceholderViewController(title: "Places", icon: "map.fill")
    case .events:
      newViewController = PlaceholderViewController(title: "Events", icon: "calendar")
    case .media:
      newViewController = PlaceholderViewController(title: "Media", icon: "photo.fill")
    case .reports:
      newViewController = PlaceholderViewController(title: "Reports", icon: "doc.text.fill")
    }
    
    // Add new view controller
    addChild(newViewController)
    containerView.addSubview(newViewController.view)
    newViewController.view.frame = containerView.bounds
    newViewController.view.autoresizingMask = [.width, .height]
    currentViewController = newViewController
  }
}

// MARK: - Placeholder View Controller
class PlaceholderViewController: NSViewController {
  
  private let titleText: String
  private let iconName: String
  
  init(title: String, icon: String) {
    self.titleText = title
    self.iconName = icon
    super.init(nibName: nil, bundle: nil)
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  override func loadView() {
    self.view = NSView()
    self.view.wantsLayer = true
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    setupUI()
  }
  
  private func setupUI() {
    // Icon
    let imageView = NSImageView()
    imageView.image = NSImage(systemSymbolName: iconName, accessibilityDescription: titleText)
    imageView.contentTintColor = .tertiaryLabelColor
    imageView.imageScaling = .scaleProportionallyDown
    imageView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(imageView)
    
    // Title
    let label = NSTextField(labelWithString: titleText)
    label.font = NSFont.systemFont(ofSize: 32, weight: .medium)
    label.textColor = .tertiaryLabelColor
    label.alignment = .center
    label.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(label)
    
    // Subtitle
    let subtitle = NSTextField(labelWithString: "Coming soon...")
    subtitle.font = NSFont.systemFont(ofSize: 14, weight: .regular)
    subtitle.textColor = .quaternaryLabelColor
    subtitle.alignment = .center
    subtitle.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(subtitle)
    
    // Layout
    NSLayoutConstraint.activate([
      imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
      imageView.widthAnchor.constraint(equalToConstant: 80),
      imageView.heightAnchor.constraint(equalToConstant: 80),
      
      label.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 20),
      label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      
      subtitle.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 8),
      subtitle.centerXAnchor.constraint(equalTo: view.centerXAnchor)
    ])
  }
}
