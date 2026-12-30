# Smart Unit & CGPA Calculator

A Flutter application designed to help students perform everyday unit conversions and calculate their Grade Point Average (GPA) using course credit units and grades.

## Features

### Unit Converter
- **Temperature:** Convert between Celsius and Fahrenheit.
- **Length:** Convert between metres, centimetres and feet.
- **Weight:** Convert between kilograms and pounds.

### CGPA Calculator
- Enter course names and credit units.
- Select grades from A to F.
- Calculate a weighted GPA based on course credit units.
- Validate course information before calculation.

## Technologies Used

- Flutter
- Dart
- Material UI

## Project Structure

```text
app2_unit_converter/
|
|-- lib/
|   |-- main.dart
|   |
|   |-- screens/
|   |   |-- home_screen.dart
|   |   |-- unit_converter.dart
|   |   `-- cgpa_calculator.dart
|   |
|   `-- utils/
|       |-- conversion_logic.dart
|       `-- cgpa_logic.dart
|
`-- test/
    `-- widget_test.dart
## Getting Started

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code

### Installation

1. Clone the repository.
2. Navigate to the project directory.
3. Install the dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

To run the application in Chrome:

```bash
flutter run -d chrome
```

## Testing

Run the automated tests using:

```bash
flutter test
```

The test suite covers the home screen, unit conversion calculations and CGPA calculation logic.

## Code Analysis

To check the project for errors and potential issues, run:

```bash
flutter analyze
```

## Author

Developed as part of the CSC307 Flutter application coursework.