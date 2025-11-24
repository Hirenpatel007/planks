# Wood Planks Calculator

A comprehensive utility application designed for wood merchants, sawmills, and carpenters to streamline calculations, invoicing, and inventory management.

## Features

### 1. Invoice Calculator
*   **Smart Calculation:** Calculate Cubic Feet (CFT) and total amount based on Width, Thickness, and Length.
*   **OCR Scanning:** Use the camera to scan handwritten or printed measurements. The app automatically detects dimensions (W x T x L) and adds them to the list.
*   **PDF Generation:** Generate professional invoices with company details and share/print them directly.

### 2. Matrix Calculator
*   **Grid Entry:** Efficiently enter quantities for standard sizes (Width x Length) in a matrix format.
*   **Voice Input:** Hands-free data entry! Tap a cell and speak the quantity.
    *   Supports **English** and **Gujarati** voice commands.
*   **Reports:** Save matrix reports and export them.

### 3. Simple Invoice (Manual)
*   A simplified interface for quick manual data entry.
*   Ideal for quick bill generation without complex scanning or matrix features.

### 4. Inventory Management
*   Track your wood stock.
*   Add, update, and delete inventory items.

### 5. Utilities
*   **Unit Converter:** Convert between various units used in the timber industry.
*   **Web Portal:** Quick access to NTPS and E-Way Bill portals.

## Tech Stack

*   **Framework:** Flutter (Dart)
*   **OCR:** Google ML Kit (Text Recognition)
*   **Voice:** Speech to Text (English & Gujarati support)
*   **Storage:** Shared Preferences
*   **Output:** PDF & Printing

## Installation

1.  Clone the repository.
2.  Run `flutter pub get` to install dependencies.
3.  Run `flutter run` to start the app.

## Build

To build the release APK:

```bash
flutter build apk --release
```

**Note:** Ensure you have a valid `key.properties` file if signing the APK.

## Permissions

The app requires the following permissions:
*   **Camera:** For OCR scanning.
*   **Microphone:** For voice input in Matrix Calculator.
*   **Storage:** For saving PDF reports.
