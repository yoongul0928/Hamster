# Hamster 🐹

A tiny and powerful mouse utility for macOS that adds gestures to your middle mouse button.

## Features

- **Middle-Click Gestures**: Navigate your Mac like a pro without touching the keyboard.
  - **Single Middle-Click**: Mission Control
  - **Drag Up**: Launchpad
  - **Drag Down**: Show Desktop
  - **Drag Left**: Move to Desktop on the right
  - **Drag Right**: Move to Desktop on the left
- **Menu Bar Control**:
  - Easily enable or disable gestures.
  - Toggle "Launch at Login" right from the menu.
  - Visual feedback for gesture status via the menu bar icon.
- **Smart Permission Handling**: Automatically detects when Accessibility permissions are granted, without needing an app restart.
- **Lightweight**: Runs quietly in the background with minimal system footprint.

## Requirements

- macOS 10.15 (Catalina) or newer.
- A mouse with a middle mouse button (or a scroll wheel that can be clicked).

## Installation and Usage

1.  Download the latest version of `Hamster.app` from the [GitHub Releases](https://github.com/yoongul0928/Hamster/releases) page.
2.  Unzip the file.
3.  **Important**: Move `Hamster.app` to your main **`/Applications`** folder. This is required for the "Launch at Login" feature to work correctly.
4.  Double-click `Hamster.app` to run it. A new hamster/mouse icon will appear in your menu bar.
5.  **Grant Permissions**: The first time you run the app, it will ask for **Accessibility** permissions. Click "Open System Settings" and enable the checkbox for `Hamster` in `System Settings > Privacy & Security > Accessibility`. The app will detect the change automatically.
6.  Click the menu bar icon to configure settings like "Gestures Enabled" and "Launch at Login".

## How to Build from Source

1.  Clone the repository:
    ```sh
    git clone https://github.com/yoongul0928/Hamster
    cd Hamster
    ```
2.  Open the project in Xcode:
    ```sh
    open Hamster.xcodeproj
    ```
3.  Select the `Hamster` scheme and press the Run button (or `Cmd+R`).

