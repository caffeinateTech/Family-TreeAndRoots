//
//  MainSplitViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 26.11.2025.
//

import Cocoa

class MainSplitViewController: NSSplitViewController {
  
  private var sidebarViewController: SidebarViewController?
  private var contentViewController: ContentViewController?
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    setupSplitView()
  }
  
  private func setupSplitView() {
    // Create sidebar
    let sidebar = SidebarViewController()
    sidebar.delegate = self
    sidebarViewController = sidebar
    
    let sidebarItem = NSSplitViewItem(sidebarWithViewController: sidebar)
    sidebarItem.minimumThickness = 200
    sidebarItem.maximumThickness = 300
    addSplitViewItem(sidebarItem)
    
    // Create main content area
    let content = ContentViewController()
    contentViewController = content
    
    let contentItem = NSSplitViewItem(viewController: content)
    addSplitViewItem(contentItem)
    
    // Configure split view behavior
    splitView.autosaveName = "MainSplitView"
    splitView.dividerStyle = .thin
  }
}

// MARK: - SidebarDelegate
extension MainSplitViewController: SidebarDelegate {
  func sidebarDidSelectItem(_ item: SidebarItem) {
    guard let contentViewController = contentViewController else { return }
    contentViewController.showContent(for: item)
  }
}
