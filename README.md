# Music Player

A feature-rich Flutter music player application that allows users to browse, select, and play audio files with an intuitive user interface.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Project Structure](#project-structure)
- [Dependencies](#dependencies)
- [Platform Support](#platform-support)
- [Installation](#installation)
- [Usage](#usage)
- [Architecture](#architecture)
- [Key Components](#key-components)
- [Permissions](#permissions)
- [Getting Started](#getting-started)

## Overview

This is a cross-platform music player application built with Flutter. It provides a modern Material Design 3 interface for playing audio files from your device. The application supports multiple platforms including Android, iOS, Windows, macOS, and Linux.

**Project Name:** media  
**Version:** 1.0.0+1  
**SDK Requirement:** Dart 3.10.1 or higher  

## Features

- 🎵 **Audio File Playback** - Play audio files from device storage
- 🎚️ **Playback Controls** - Play, pause, next, previous, and seek functionality
- 📊 **Progress Tracking** - Visual progress bar with current time and duration display
- 📁 **File Browser** - Browse and select audio files using file picker
- 🎨 **Modern UI** - Material Design 3 interface with smooth animations
- 🔊 **Volume Control** - Adjust playback volume
- ⏱️ **Time Display** - Formatted time display for duration and current position
- 🔄 **Playlist Navigation** - Navigate through multiple audio files
- 📱 **Cross-Platform** - Works on Android, iOS, Windows, macOS, and Linux

## Project Structure

```
Flutter_Projects/Music_player/
├── lib/
│   └── main.dart                 # Main application entry point and UI
├── android/                      # Android-specific configuration
│   ├── app/
│   │   └── src/                 # Android source code
│   ├── gradle/                  # Gradle configuration
│   ├── build.gradle.kts         # Android build configuration
│   └── settings.gradle.kts      # Gradle settings
├── ios/                         # iOS-specific configuration
│   ├── Runner/                  # iOS app runner
│   ├── Runner.xcodeproj/        # Xcode project
│   └── Runner.xcworkspace/      # Xcode workspace
├── windows/                     # Windows-specific configuration
├── macos/                       # macOS-specific configuration
├── linux/                       # Linux-specific configuration
├── web/                         # Web configuration
├── assets/                      # Application assets
├── build/                       # Build output directory
├── pubspec.yaml                 # Flutter dependencies and configuration
├── analysis_options.yaml        # Dart analysis configuration
├── README.md                    # This file
└── test/
    └── widget_test.dart         # Widget tests

```

## Dependencies

### Core Dependencies
- **flutter** - Flutter SDK
- **just_audio: ^0.9.0** - Audio playback library for Flutter
- **file_picker: ^8.1.6** - File selection dialog for browsing audio files
- **permission_handler: ^12.0.1** - Handle runtime permissions (storage access)
- **audio_session: ^0.1.6** - Manage audio session and focus
- **cupertino_icons: ^1.0.8** - iOS-style icons

### Dev Dependencies
- **flutter_test** - Flutter testing framework
- **flutter_lints: ^6.0.0** - Linting rules for Dart code

## Platform Support

| Platform | Status | Details |
|----------|--------|---------|
| Android | ✅ Full | Configured in `android/app/build.gradle.kts` |
| iOS | ✅ Full | Configured in `ios/Runner.xcodeproj/` |
| Windows | ✅ Full | Configured in `windows/CMakeLists.txt` |
| macOS | ✅ Full | Configured in `macos/Runner.xcodeproj/` |
| Linux | ✅ Full | Configured in `linux/CMakeLists.txt` |
| Web | ⚠️ Partial | Basic setup available in `web/` |

## Installation

### Prerequisites
- Flutter SDK installed (version 3.10.1 or higher)
- Dart SDK (included with Flutter)
- Android Studio / Xcode / VS Code with Flutter extension

### Steps

1. **Clone/Open the project**
   ```bash
   cd Music_player
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   # For Android
   flutter run -d android

   # For iOS
   flutter run -d ios

   # For Windows
   flutter run -d windows

   # For macOS
   flutter run -d macos

   # For Linux
   flutter run -d linux
   ```

4. **Build for release**
   ```bash
   # Android APK
   flutter build apk

   # iOS IPA
   flutter build ios

   # Windows executable
   flutter build windows

   # macOS app bundle
   flutter build macos

   # Linux executable
   flutter build linux
   ```

## Usage

1. **Launch the Application**
   - Start the app on your preferred platform

2. **Browse Audio Files**
   - Tap the file picker button to browse device storage
   - Navigate to your music folder
   - Select audio files to create a playlist

3. **Playback Controls**
   - **Play/Pause**: Toggle playback with the play button
   - **Next**: Jump to the next track
   - **Previous**: Return to the previous track
   - **Seek**: Drag the progress bar to seek to a specific time
   - **Volume**: Adjust volume using device controls

4. **View Information**
   - Current song name is displayed
   - Current playback time and total duration shown
   - Progress bar indicates playback position

## Architecture

### Main Components

**MyApp (Root Widget)**
- Initializes Material Design 3 theme
- Sets up application branding and styling
- Entry point for the application

**MediaPlayer (Main Screen)**
- Handles file selection and permission requests
- Manages the audio player instance
- Displays list of selected songs
- Navigates to PlayerScreen for playback

**PlayerScreen (Playback Interface)**
- Displays current song information
- Shows playback controls (play, pause, next, previous)
- Renders progress bar with seek functionality
- Updates UI based on player state

### State Management

The application uses Flutter's built-in `StatefulWidget` pattern for state management:

- **AudioPlayer**: Instance managed at MediaPlayer level
- **Stream Listeners**: 
  - `playerStateStream` - Tracks play/pause state
  - `durationStream` - Tracks total song duration
  - `positionStream` - Tracks current playback position

### Audio Handling

The application uses the `just_audio` package which provides:
- Multi-platform audio playback
- Streaming support
- Playback state management
- Duration and position tracking

## Key Components

### Classes

**MyApp**
- Defines application theme and initial route
- Material Design 3 styling with blue color scheme

**MediaPlayer**
- Main navigation screen
- Handles file selection via FilePicker
- Manages permissions (storage access)
- Maintains audio player instance

**PlayerScreen**
- Receives AudioPlayer, song paths, song names, and initial index
- Displays player UI with controls
- Manages playback state and position

### Methods

**_formatTime(Duration)**
- Formats duration to readable time string
- Returns "MM:SS" or "HH:MM:SS" format

**_playNext()**
- Advances to next song in playlist
- Triggers UI update via callback

**Audio Control Methods**
- Play/pause through AudioPlayer
- Seek to position
- Navigate between tracks

## Permissions

### Android
- `STORAGE`: Read audio files from device storage
- `READ_EXTERNAL_STORAGE`: Required for file access

### iOS
- File access requires proper entitlements in `Info.plist`

### Desktop (Windows/macOS/Linux)
- Standard file system permissions apply

The application uses `permission_handler` package to request and manage these permissions at runtime.

## Building and Deployment

### Android
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### iOS
```bash
flutter build ios --release
# Output: build/ios/ipa/
```

### Windows
```bash
flutter build windows --release
# Output: build/windows/runner/Release/
```

### macOS
```bash
flutter build macos --release
# Output: build/macos/Build/Products/Release/
```

### Linux
```bash
flutter build linux --release
# Output: build/linux/x64/release/bundle/
```

## Configuration Files

### pubspec.yaml
- Defines project metadata, dependencies, and assets
- Specifies Material Design icons usage
- Configures asset directories

### analysis_options.yaml
- Sets Dart analysis rules and linting configuration
- Enforces code quality standards

### Android Build Files
- `android/build.gradle.kts` - Root Gradle configuration
- `android/app/build.gradle.kts` - App-level build configuration
- `android/gradle.properties` - Gradle properties

### iOS Configuration
- `ios/Runner.xcodeproj/project.pbxproj` - Xcode project configuration
- `ios/Runner/Info.plist` - iOS app metadata

## Troubleshooting

### Common Issues

**Permission Denied on Storage**
- Check if app has storage permissions
- Use PermissionHandler to request permissions
- On Android 6+, runtime permissions are required

**Audio Playback Issues**
- Ensure audio file format is supported (MP3, WAV, etc.)
- Check AudioSession configuration
- Verify just_audio compatibility

**Build Failures**
- Run `flutter clean` to clear build cache
- Run `flutter pub get` to refresh dependencies
- Check platform-specific requirements (SDK versions)

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Just Audio Package](https://pub.dev/packages/just_audio)
- [File Picker Package](https://pub.dev/packages/file_picker)
- [Permission Handler Package](https://pub.dev/packages/permission_handler)
- [Material Design 3](https://m3.material.io/)

## Getting Started with Flutter

New to Flutter? Check these resources:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)
- [Online documentation](https://docs.flutter.dev/) - Tutorials, samples, and API reference

## Future Enhancements

Potential features for future versions:
- 📚 Playlist management
- ❤️ Favorite songs
- 🔊 Audio equalizer
- 🎼 Music metadata display
- 🌙 Dark mode theme
- 📊 Play statistics
- 🔀 Shuffle and repeat modes
- 🎙️ Lyrics display

## License

This project is configured with `publish_to: 'none'`, indicating it's a private application not intended for pub.dev distribution.

## Contributing

For contributions to this project, ensure code follows the Flutter and Dart best practices as defined in `analysis_options.yaml`.

---

**Version:** 1.0.0+1  
**Last Updated:** December 2025  
**Flutter Version:** 3.10.1+
