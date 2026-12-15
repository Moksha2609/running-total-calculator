# Running Total Calculator

A Flutter Android calculator for CSC 4360. The calculator evaluates operations from left to right as each new operator is selected. For example, `2 + 3 × 4 =` produces `20`.

## Features

- Digits 0–9 and the four arithmetic operations with a visible running total.
- Light and dark themes, switched from the header.
- All clear (AC), which resets the entire calculation.
- Recoverable errors for division by zero and non-finite results. Enter a digit or press AC to recover.
- Accessible button labels and a live result announcement. The keypad scrolls on short screens.

## Run locally

Install Flutter with Dart 3.13.7 or a compatible newer SDK and configure the Android SDK. Then run

```sh
flutter doctor
flutter pub get
flutter run
```

Choose an Android emulator or connected device when prompted.

## Verify and build

```sh
flutter analyze
flutter test
flutter build apk --release
```

The release APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The generated Android project uses the debug signing key for local installation. Configure a private release key before distributing through an app store.

## Input behavior

An operator commits the current operand and shows the running total. A second operator before a digit replaces the pending operator. Equals is ignored while waiting for an operand. A digit after equals starts a new calculation. An operator after equals continues from the result. AC resets the display, accumulator, pending operator, and phase.

## Source and tests

- `lib/calculator.dart` contains the calculator state and arithmetic.
- `lib/main.dart` contains the responsive interface and theme switch.
- `test/calculator_test.dart` covers state transitions and error recovery.
- `test/widget_test.dart` covers keypad interaction, narrow layout, and theme switching.

The implementation rationale and named APK are submission artifacts and are kept outside version control in the local `deliverables` folder.
