//
//  WelcomeViewController.swift
//  Family TreeAndRoots
//
//  Created by Tamas Rares on 05.12.2025.
//

import Cocoa
import AuthenticationServices

class WelcomeViewController: NSViewController {
  
  // MARK: - Properties
  var onAuthenticationComplete: (() -> Void)?
  
  private var blurView: NSVisualEffectView!
  private var contentContainerView: NSView!
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    setupBlurBackground()
    setupSignInUI()
  }
  
  // MARK: - UI Setup
  private func setupBlurBackground() {
    // Create blur effect view
    blurView = NSVisualEffectView(frame: view.bounds)
    blurView.autoresizingMask = [.width, .height]
    blurView.blendingMode = .behindWindow
    blurView.state = .active
    blurView.material = .sidebar  // Nice blur material
    view.addSubview(blurView, positioned: .below, relativeTo: nil)
  }
  
  private func setupSignInUI() {
    // Content container - full width with padding
    contentContainerView = NSView()
    contentContainerView.wantsLayer = true
    contentContainerView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(contentContainerView)
    
    // App icon/logo
    let iconView = NSImageView()
    iconView.image = NSImage(systemSymbolName: "tree.fill", accessibilityDescription: "Family Tree")
    iconView.contentTintColor = .controlAccentColor
    iconView.imageScaling = .scaleProportionallyDown
    iconView.translatesAutoresizingMaskIntoConstraints = false
    contentContainerView.addSubview(iconView)
    
    // App title
    let titleLabel = NSTextField(labelWithString: "Family TreeAndRoots")
    titleLabel.font = NSFont.systemFont(ofSize: 36, weight: .bold)
    titleLabel.alignment = .center
    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    contentContainerView.addSubview(titleLabel)
    
    // Subtitle
    let subtitleLabel = NSTextField(labelWithString: "Build and preserve your family history")
    subtitleLabel.font = NSFont.systemFont(ofSize: 16, weight: .regular)
    subtitleLabel.textColor = .secondaryLabelColor
    subtitleLabel.alignment = .center
    subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
    contentContainerView.addSubview(subtitleLabel)
    
    // Sign in with Apple button
    let signInButton = NSButton()
    signInButton.title = "Sign in with Apple"
    signInButton.image = NSImage(systemSymbolName: "applelogo", accessibilityDescription: "Apple")
    signInButton.imagePosition = .imageLeading
    signInButton.bezelStyle = .rounded
    signInButton.contentTintColor = .controlAccentColor
    signInButton.target = self
    signInButton.action = #selector(signInWithAppleClicked)
    signInButton.translatesAutoresizingMaskIntoConstraints = false
    contentContainerView.addSubview(signInButton)
    
    // Privacy note
    let privacyLabel = NSTextField(labelWithString: "Your data is private and secure")
    privacyLabel.font = NSFont.systemFont(ofSize: 12, weight: .regular)
    privacyLabel.textColor = .tertiaryLabelColor
    privacyLabel.alignment = .center
    privacyLabel.translatesAutoresizingMaskIntoConstraints = false
    contentContainerView.addSubview(privacyLabel)
    
    // Quit button
    let quitButton = NSButton()
    quitButton.title = "Quit"
    quitButton.bezelStyle = .rounded
    quitButton.target = self
    quitButton.action = #selector(quitApp)
    quitButton.translatesAutoresizingMaskIntoConstraints = false
    contentContainerView.addSubview(quitButton)
    
    // Layout - fill entire view with content centered
    NSLayoutConstraint.activate([
      // Container fills entire view
      contentContainerView.topAnchor.constraint(equalTo: view.topAnchor),
      contentContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      contentContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      contentContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      
      // Icon centered vertically
      iconView.centerXAnchor.constraint(equalTo: contentContainerView.centerXAnchor),
      iconView.centerYAnchor.constraint(equalTo: contentContainerView.centerYAnchor, constant: -120),
      iconView.widthAnchor.constraint(equalToConstant: 120),
      iconView.heightAnchor.constraint(equalToConstant: 120),
      
      // Title
      titleLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 32),
      titleLabel.centerXAnchor.constraint(equalTo: contentContainerView.centerXAnchor),
      titleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: contentContainerView.leadingAnchor, constant: 60),
      titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentContainerView.trailingAnchor, constant: -60),
      
      // Subtitle
      subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
      subtitleLabel.centerXAnchor.constraint(equalTo: contentContainerView.centerXAnchor),
      subtitleLabel.leadingAnchor.constraint(greaterThanOrEqualTo: contentContainerView.leadingAnchor, constant: 60),
      subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentContainerView.trailingAnchor, constant: -60),
      
      // Sign in button
      signInButton.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 48),
      signInButton.centerXAnchor.constraint(equalTo: contentContainerView.centerXAnchor),
      signInButton.widthAnchor.constraint(equalToConstant: 240),
      signInButton.heightAnchor.constraint(equalToConstant: 44),
      
      // Privacy
      privacyLabel.topAnchor.constraint(equalTo: signInButton.bottomAnchor, constant: 32),
      privacyLabel.centerXAnchor.constraint(equalTo: contentContainerView.centerXAnchor),
      
      // Quit button
      quitButton.topAnchor.constraint(equalTo: privacyLabel.bottomAnchor, constant: 24),
      quitButton.centerXAnchor.constraint(equalTo: contentContainerView.centerXAnchor),
      quitButton.widthAnchor.constraint(equalToConstant: 100)
    ])
  }
  
  // MARK: - Actions
  @objc private func signInWithAppleClicked() {
    AuthenticationManager.shared.signInWithApple(from: self) { [weak self] result in
      DispatchQueue.main.async {
        switch result {
        case .success(let owner):
          print("✓ Sign in successful: \(owner.appleUserID)")
          self?.onAuthenticationComplete?()
          
        case .failure(let error):
          self?.showError(error)
        }
      }
    }
  }
  
  private func showError(_ error: Error) {
    let alert = NSAlert()
    alert.messageText = "Sign In Failed"
    alert.informativeText = error.localizedDescription
    alert.alertStyle = .warning
    alert.addButton(withTitle: "OK")
    alert.runModal()
  }
  
  @objc private func quitApp() {
    let alert = NSAlert()
    alert.messageText = "Quit Family TreeAndRoots?"
    alert.informativeText = "You can sign in later to access your family tree."
    alert.alertStyle = .informational
    alert.addButton(withTitle: "Quit")
    alert.addButton(withTitle: "Cancel")
    
    let response = alert.runModal()
    if response == .alertFirstButtonReturn {
      // Dismiss sheet first, then quit
      dismiss(self)
      DispatchQueue.main.async {
        NSApp.terminate(nil)
      }
    }
  }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding
extension WelcomeViewController: ASAuthorizationControllerPresentationContextProviding {
  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    return view.window!
  }
}
