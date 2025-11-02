# AppLocker for macOS

A native macOS application that allows you to password-protect and lock installed applications on your Mac. Control which apps can be launched with a master password system.

## Features

- **App Discovery**: Automatically scans and lists all installed macOS applications
- **Password Protection**: Secure master password stored in macOS Keychain
- **Lock/Unlock Apps**: Toggle individual apps to require password authentication before launching
- **Launch Monitoring**: Real-time monitoring of app launches with password prompts for locked apps
- **Modern UI**: Clean SwiftUI interface with search functionality
- **Settings**: Change master password or reset the system
- **Security**: Uses macOS Keychain for secure password storage

## Screenshots

The app provides:
- Main view listing all installed applications with lock/unlock toggles
- Password setup view for first-time users
- Unlock view when AppLocker itself is locked
- Settings panel for password management
- Real-time search and filtering

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15.0 or later (for building from source)

## Installation

### Building from Source

1. Clone this repository:
   ```bash
   git clone <repository-url>
   cd applocker
   ```

2. Open the project in Xcode:
   ```bash
   open AppLocker.xcodeproj
   ```

3. Build and run the project:
   - Select your target Mac in Xcode
   - Press `Cmd + R` to build and run
   - Or use Product > Build (Cmd + B) then Product > Run

## How to Use

### First Launch

1. When you first launch AppLocker, you'll be prompted to set a master password
2. Enter a password (minimum 4 characters) and confirm it
3. This password will be securely stored in your macOS Keychain

### Locking Apps

1. Browse or search for the app you want to lock
2. Click the "Unlocked" button next to the app to lock it
3. The button will change to "Locked" and turn red
4. The app is now protected

### Launching Locked Apps

1. When you try to launch a locked app, it will be immediately terminated
2. A password prompt will appear asking for your master password
3. Enter the correct password to launch the app
4. If the password is incorrect, the app will not launch

### Unlocking Apps

1. Find the locked app in the AppLocker list
2. Click the "Locked" button to unlock it
3. The app can now be launched normally without a password

### Locking AppLocker Itself

1. Click the "Lock AppLocker" button in the top-right corner
2. AppLocker will lock itself and require your master password to access
3. Your locked apps will continue to be monitored even when AppLocker is locked

### Changing Password

1. Open Settings (AppLocker > Settings or Cmd + ,)
2. Enter your current password
3. Enter and confirm your new password
4. Click "Change Password"

### Resetting the System

1. Open Settings (AppLocker > Settings)
2. Click "Reset Password" in the Danger Zone section
3. Confirm the action
4. This will delete your master password and unlock all apps
5. You'll need to set up a new master password

## Technical Details

### Architecture

The app is built using:
- **SwiftUI** for the user interface
- **Combine** for reactive state management
- **AppKit/NSWorkspace** for app discovery and launch monitoring
- **Security framework** for Keychain integration
- **UserDefaults** for persisting locked app list

### Key Components

- **AppManager**: Manages the list of installed apps and their lock states
- **PasswordManager**: Handles password storage, verification, and Keychain operations
- **AppMonitor**: Monitors app launches and intercepts locked apps
- **InstalledApp**: Model representing an installed application
- **Views**: SwiftUI views for different screens (ContentView, PasswordSetupView, UnlockView, SettingsView)

### How It Works

1. **App Discovery**: Scans `/Applications`, `/System/Applications`, and `~/Applications` for `.app` bundles
2. **Lock State Persistence**: Stores locked app bundle identifiers in UserDefaults
3. **Launch Monitoring**: Uses NSWorkspace notifications to detect app launches
4. **App Blocking**: When a locked app launches, it's immediately terminated and a password prompt is shown
5. **Password Verification**: Compares entered password with Keychain-stored master password
6. **Relaunching**: If password is correct, the app is relaunched using NSWorkspace

### Security Considerations

- Master password is stored securely in macOS Keychain
- App sandbox is disabled to allow monitoring of app launches (required for functionality)
- Automation permission is required for Apple Events (to monitor app launches)
- The app cannot prevent apps from being launched via command line or script

### Limitations

- Apps can still be launched from Terminal or scripts (this is an OS limitation)
- System apps may require additional permissions
- The app must be running to monitor and block locked apps
- First launch after system restart requires AppLocker to be running

## Permissions

The app requires the following permissions:

- **Automation (Apple Events)**: To monitor app launches
- **Accessibility**: May be required on some systems for full functionality

You'll be prompted to grant these permissions when first running the app.

## Building for Distribution

To build the app for distribution:

1. Open the project in Xcode
2. Select Product > Archive
3. Once archived, select Distribute App
4. Follow the prompts to export or upload to the App Store

Note: For distribution outside the App Store, you may need to notarize the app with Apple.

## Troubleshooting

### Apps are not being blocked
- Make sure AppLocker is running in the background
- Check System Settings > Privacy & Security > Automation and ensure AppLocker has permission
- Try relaunching AppLocker

### Password prompt doesn't appear
- Grant AppLocker necessary permissions in System Settings
- Restart AppLocker
- Check that the app is actually marked as locked in the AppLocker list

### Cannot find some apps
- Click the "Refresh" button to rescan for apps
- Some apps in non-standard locations may not be detected
- Check that the app is actually installed in /Applications or ~/Applications

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

This project is provided as-is for educational and personal use.

## Disclaimer

This app is designed for personal use to help manage app access on your own Mac. It should not be relied upon as a security solution, as apps can still be launched through command-line tools or scripts. Use at your own discretion.
