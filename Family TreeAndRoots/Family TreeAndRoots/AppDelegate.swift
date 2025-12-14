//
//  AppDelegate.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 26.11.2025.
//

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {
  
  func applicationDidFinishLaunching(_ aNotification: Notification) {
    // Always set up the main window with MainSplitViewController
    setupMainWindow()
    
    // Then check authentication and show overlays if needed
    checkAuthenticationAndShowOverlay()
  }
  
  func applicationWillTerminate(_ aNotification: Notification) {
    // Insert code here to tear down your application
  }
  
  func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
  
  // MARK: - Setup
  private func setupMainWindow() {
    guard let window = NSApplication.shared.windows.first else { return }
    
    // Set window size constraints
    window.minSize = NSSize(width: 1200, height: 800)
    window.setContentSize(NSSize(width: 1200, height: 800))
    
    // Center window
    window.center()
    
    // Always set MainSplitViewController as the base content
    let mainVC = MainSplitViewController()
    window.contentViewController = mainVC
  }
  
  private func checkAuthenticationAndShowOverlay() {
    guard let window = NSApplication.shared.windows.first,
          let mainVC = window.contentViewController else { return }
    
    let authManager = AuthenticationManager.shared
    
    if !authManager.isAuthenticated {
      // Show welcome screen as modal overlay
      showWelcomeOverlay(on: mainVC)
      print("→ Showing Welcome overlay")
      
    } else if !authManager.hasOwnerProfile {
      // Show profile creation as modal overlay
      showProfileCreationOverlay(on: mainVC)
      print("→ Showing Profile Creation overlay")
      
    } else {
      // User is fully authenticated, just show main app
      print("→ Main App ready")
    }
  }
  
  private func showWelcomeOverlay(on parentVC: NSViewController) {
    let welcomeVC = WelcomeViewController()
    welcomeVC.onAuthenticationComplete = { [weak self] in
      // Authentication successful, now show profile creation
      self?.showProfileCreationOverlay(on: parentVC)
    }
    
    // Present as sheet (centered modal)
    parentVC.presentAsSheet(welcomeVC)
  }
  
  private func showProfileCreationOverlay(on parentVC: NSViewController) {
    let profileVC = CreateProfileViewController()
    profileVC.onProfileComplete = {
      // Profile creation complete, just dismiss
      parentVC.dismiss(profileVC)
    }
    
    // If welcome screen is showing, dismiss it first
    if let presentedVC = parentVC.presentedViewControllers?.first {
      parentVC.dismiss(presentedVC)
    }
    
    // Present profile creation as sheet
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
      parentVC.presentAsSheet(profileVC)
    }
  }
}
