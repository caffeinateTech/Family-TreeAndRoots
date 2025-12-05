//
//  ViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 26.11.2025.
//

import Cocoa

class ViewController: NSViewController {
  
  private var splitViewController: MainSplitViewController!

  override func viewDidLoad() {
    super.viewDidLoad()
    
    setupSplitView()
  }
  
  private func setupSplitView() {
    // Create and add the main split view controller
    splitViewController = MainSplitViewController()
    addChild(splitViewController)
    view.addSubview(splitViewController.view)
    splitViewController.view.frame = view.bounds
    splitViewController.view.autoresizingMask = [.width, .height]
  }

  override var representedObject: Any? {
    didSet {
      // Update the view, if already loaded.
    }
  }
}


