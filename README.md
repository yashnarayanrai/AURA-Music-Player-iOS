# AURA — Music Player for iOS

**Feel Every Beat.**

AURA is a native iOS music player application developed using Swift and SwiftUI. The project focuses on audio playback, interactive playback controls, and real-time audio visualisations using Apple's native audio frameworks.

## App Preview

Home Screen

<img src="https://github.com/yashnarayanrai/AURA-Music-Player-iOS/blob/14891a21270156f46a0d86171dcac168d7494d09/Home.png" alt="Project Screenshot" width="400">

Now Playing

<img src="https://github.com/yashnarayanrai/AURA-Music-Player-iOS/blob/14891a21270156f46a0d86171dcac168d7494d09/Player.png" alt="Project Screenshot" width="400">

Music Library

<img src="https://github.com/yashnarayanrai/AURA-Music-Player-iOS/blob/14891a21270156f46a0d86171dcac168d7494d09/Library.png" alt="Project Screenshot" width="400">

Audio Visualizer

<img src="https://github.com/yashnarayanrai/AURA-Music-Player-iOS/blob/14891a21270156f46a0d86171dcac168d7494d09/Visual.png" alt="Project Screenshot" width="400">

## Features

- **Audio Playback:** Play and pause audio tracks.
- **Track Navigation:** Skip to the next or previous track.
- **Progress Tracking:** View playback progress and seek to a selected position.
- **Waveform Visualisation:** Display waveform data generated from audio samples.
- **Equalizer Visualisation:** Display audio-reactive equalizer bars.
- **Frequency Spectrum:** Visualise frequency information extracted from audio.
- **Music Library:** Browse and select available tracks.
- **Player Interface:** Dark-themed interface with playback information and controls.
- **Audio Error Handling:** Handle missing or unsupported audio files.
- **Playback Interruptions:** Handle audio session interruptions.

## Technologies Used

- Swift
- SwiftUI
- AVFoundation
- Accelerate
- Combine
- Xcode

## Architecture

The application follows a Model-View-ViewModel (MVVM) structure.

- **Models:** Represent music tracks and library data.
- **Views:** Provide the Home, Player, Library and Visualizer interfaces.
- **ViewModels:** Manage application state and coordinate user interactions.
- **Services:** Handle audio playback, audio session management and audio analysis.
- **Components:** Contain reusable interface elements and theme styling.

## Audio Processing

AURA uses AVFoundation for audio playback and audio-buffer access.

The audio analysis component processes audio samples to generate data for the waveform, equalizer and frequency spectrum visualisations. Accelerate is used for digital signal processing operations.

Visualisation data is published to the SwiftUI interface for display.

## Requirements

- macOS with Xcode installed
- Xcode 14.2 or later
- iOS deployment target: iOS 16.0 or later
- Swift 5.7 or compatible version

## Setup and Installation

1. Clone or download this repository.
2. Open `AuraMusicPlayer.xcodeproj` in Xcode.
3. Select the AURA application target.
4. Check the iOS deployment target.
5. Add your legally licensed MP3 audio files to the application's audio resources.
6. Confirm that the audio files are included in the application target's Copy Bundle Resources.
7. Ensure the filenames in `MusicLibrary.swift` match the audio filenames included in the bundle.
8. Select an iOS Simulator or connected iPhone.
9. Press **Run** in Xcode.

## Audio Resources

Audio files are not included in this repository unless they are appropriately licensed for redistribution.

To test playback, add your own licensed MP3 files to the application bundle and configure their filenames in `MusicLibrary.swift`.

## Project Structure

```text
AuraMusicPlayer/
├── App/
├── Models/
├── Views/
│   ├── Home/
│   ├── Player/
│   ├── Library/
│   └── Visualizer/
├── ViewModels/
├── Services/
│   ├── AudioPlayerService.swift
│   └── AudioAnalyzer.swift
├── Components/
└── Resources/
    └── Audio/
```

## Testing

The application should be tested for:

- Audio loading and playback.
- Play, pause, next and previous controls.
- Progress tracking and seeking.
- Audio visualisation updates during playback.
- Missing audio file handling.
- Audio session interruptions.
- Playback completion and track navigation.

## Project Objective

This project was developed as an iOS internship hiring assignment to demonstrate native iOS application development, audio framework integration, SwiftUI interface development, and audio visualisation.

---

**Developed by:** Yash Narayan Rai  
**Project:** AURA — Music Player for iOS  
**Platform:** iOS 16+

**AURA — Feel Every Beat.**
