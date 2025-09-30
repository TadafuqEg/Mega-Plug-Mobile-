# 📱 MegaPlug Mobile App - Comprehensive Onboarding Documentation

## 🚀 Overview

Welcome to the **MegaPlug Mobile App** - a comprehensive Flutter-based cross-platform application for Electric Vehicle (EV) charging management. This guide will help you understand, set up, and work with the mobile application effectively.

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture & Technology Stack](#architecture--technology-stack)
3. [Project Structure](#project-structure)
4. [Setup & Installation](#setup--installation)
5. [Configuration](#configuration)
6. [Main Features](#main-features)
7. [API Integration](#api-integration)
8. [WebSocket Real-time Features](#websocket-real-time-features)
9. [Testing](#testing)
10. [Deployment](#deployment)
11. [Troubleshooting](#troubleshooting)
12. [Development Guidelines](#development-guidelines)

---

## 🎯 Project Overview

### What is MegaPlug Mobile App?

MegaPlug is a comprehensive EV charging management platform that includes:
- **Mobile App**: Flutter-based iOS/Android application
- **Backend API**: Laravel-based RESTful API service
- **Dashboard**: Angular-based web dashboard
- **Real-time System**: WebSocket-based real-time communication

### Key Features

- 🔐 **User Authentication** - Secure login/registration with OTP verification
- 🗺️ **Station Discovery** - Find charging stations using Google Maps
- ⚡ **Charging Management** - Start/stop charging sessions with QR code scanning
- 💰 **Digital Wallet** - Manage payments and transactions
- 📱 **Real-time Updates** - Live charging progress and station status
- 🔔 **Push Notifications** - Firebase Cloud Messaging integration
- 🌍 **Multi-language** - English and Arabic support
- 🎨 **Dual Themes** - Original and NeoCharge themes

---

## 🏗️ Architecture & Technology Stack

### Core Technologies

| Component | Technology | Version |
|-----------|------------|---------|
| **Framework** | Flutter | 3.6.1+ |
| **Language** | Dart | 3.6.1+ |
| **State Management** | GetX | 4.7.2 |
| **Architecture** | Clean Architecture | - |
| **HTTP Client** | Dio | 5.9.0 |
| **Local Storage** | GetStorage | 2.1.1 |
| **Maps** | Google Maps Flutter | 2.13.1 |
| **QR Scanner** | Mobile Scanner | 7.0.1 |
| **Notifications** | Firebase Cloud Messaging | 16.0.1 |
| **Real-time** | WebSocket Channel | 3.0.0 |
| **Payment** | PayMob Integration | 0.0.9 |

### Architecture Pattern

The app follows **Clean Architecture** with clear separation of concerns:

```
lib/
├── config/          # Configuration and constants
├── data/            # Data layer (repositories, API responses)
├── domain/          # Domain layer (entities, repositories)
├── presentation/    # Presentation layer (screens, controllers)
└── widgets/         # Reusable UI components
```

### State Management

- **GetX** for state management, dependency injection, and navigation
- **Reactive programming** with observables
- **Controller-based** architecture for screen logic

---

## 📁 Project Structure

### Directory Organization

```
mp-mobile/
├── android/                 # Android-specific files
├── ios/                     # iOS-specific files
├── lib/                     # Main application code
│   ├── config/              # Configuration files
│   │   ├── clients/         # API and WebSocket clients
│   │   ├── constants.dart   # App constants
│   │   ├── environment.dart # Environment configuration
│   │   ├── theme/           # App themes and colors
│   │   └── language/        # Internationalization
│   ├── core/                # Core utilities and services
│   ├── data/                # Data layer
│   │   ├── api_responses/   # API response models
│   │   ├── models/          # Data models
│   │   ├── repositories/    # Repository implementations
│   │   └── services/        # API and business services
│   ├── domain/              # Domain layer
│   │   ├── entities/        # Business entities
│   │   └── repositories/    # Repository interfaces
│   ├── presentation/        # Presentation layer
│   │   ├── interface_controllers/ # GetX controllers
│   │   ├── splash/          # Splash screen
│   │   ├── auth/            # Authentication screens
│   │   ├── home/            # Home and dashboard
│   │   ├── stations/        # Station-related screens
│   │   ├── charging/        # Charging session screens
│   │   ├── wallet/          # Wallet and payment screens
│   │   ├── profile/         # Profile management
│   │   └── examples/        # Example and demo screens
│   ├── widgets/             # Reusable UI components
│   ├── main.dart            # App entry point
│   └── megaplug_app.dart    # Main app widget
├── assets/                  # Static assets
│   ├── images/              # Images and icons
│   ├── fonts/               # Custom fonts
│   └── anim/                # Lottie animations
├── test/                    # Test files
├── pubspec.yaml             # Dependencies and configuration
└── README.md                # Project documentation
```

### Key Files

- **`main.dart`** - Application entry point with Firebase initialization
- **`megaplug_app.dart`** - Main app widget with theme management
- **`config/environment.dart`** - Environment configuration (local, dev, staging, production)
- **`config/constants.dart`** - App-wide constants and configurations

---

## 🛠️ Setup & Installation

### Prerequisites

1. **Flutter SDK** (3.6.1 or higher)
2. **Dart SDK** (3.6.1 or higher)
3. **Android Studio** or **VS Code** with Flutter extensions
4. **Xcode** (for iOS development on macOS)
5. **Git** for version control

### Installation Steps

#### 1. Clone the Repository

```bash
git clone <repository-url>
cd mp-mobile
```

#### 2. Install Dependencies

```bash
flutter pub get
```

#### 3. Configure Environment

Create a `.env` file in the root directory:

```env
# API Configuration
API_BASE_URL=http://192.168.60.37:8000/api/v1/
WEBSOCKET_URL=ws://192.168.60.37:8083

# Firebase Configuration (if using Firebase)
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key

# PayMob Configuration
PAYMOB_API_KEY=your-paymob-key
PAYMOB_INTEGRATION_ID=your-integration-id
```

#### 4. Platform-Specific Setup

##### Android Setup

1. **Update `android/app/build.gradle`**:
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

2. **Add permissions in `android/app/src/main/AndroidManifest.xml`**:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.VIBRATE" />
```

##### iOS Setup

1. **Update `ios/Runner/Info.plist`**:
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to scan QR codes</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to find nearby charging stations</string>
```

2. **Configure Firebase** (if using Firebase):
   - Add `GoogleService-Info.plist` to `ios/Runner/`
   - Update `ios/Runner.xcodeproj/project.pbxproj`

#### 5. Run the Application

```bash
# For Android
flutter run

# For iOS (macOS only)
flutter run -d ios

# For specific device
flutter devices
flutter run -d <device-id>
```

---

## ⚙️ Configuration

### Environment Configuration

The app supports multiple environments through `lib/config/environment.dart`:

```dart
class Environment {
  static const AppMode appMode = AppMode.local;
  
  // API URLs for different environments
  final String _localBaseUrl = 'http://192.168.60.37:8000/api/v1/';
  final String _developmentBaseUrl = 'https://dev.mega-plug.com/api/v1/';
  final String _stagingBaseUrl = 'http://138.68.71.240:82/api/v1/';
  final String _liveBaseUrl = 'http://138.68.71.240/api/v1/';
  
  // WebSocket URLs
  final String _localWebSocketUrl = 'ws://192.168.60.37:8083';
  final String _developmentWebSocketUrl = 'wss://dev.mega-plug.com:8083';
  // ... other environments
}
```

### Theme Configuration

The app supports two themes:

1. **Original Theme** - Material Design with light theme
2. **NeoCharge Theme** - Futuristic neon theme with cyberpunk aesthetics

Theme selection is managed through `AppThemeController` in `megaplug_app.dart`.

### Language Configuration

Supported languages:
- **English** (en_US) - Default
- **Arabic** (ar_SA) - RTL support

Language files are located in `lib/config/language/`.

---

## 🎯 Main Features

### 1. Authentication System

#### Features
- User registration with email/phone
- OTP verification
- Password reset
- Profile management with image upload
- Secure token-based authentication

#### Key Screens
- `SplashScreen` - App initialization
- `LoginScreen` - User authentication
- `RegisterScreen` - New user registration
- `OtpVerificationScreen` - OTP verification
- `ProfileScreen` - User profile management

### 2. Station Discovery

#### Features
- Google Maps integration
- Real-time station status
- Search and filtering
- Station details and reviews
- Navigation integration

#### Key Screens
- `HomeScreen` - Main dashboard with map
- `StationsListScreen` - List view of stations
- `StationDetailsScreen` - Detailed station information
- `MapScreen` - Interactive map view

### 3. Charging Management

#### Features
- QR code scanning for station identification
- Charging session initiation
- Real-time session monitoring
- Session termination
- Charging history

#### Key Screens
- `ChargingScreen` - Main charging interface
- `QrScannerScreen` - QR code scanning
- `ChargingSessionScreen` - Active session monitoring
- `ChargingHistoryScreen` - Past sessions

### 4. Wallet & Payments

#### Features
- Digital wallet management
- Balance checking
- Credit addition via PayMob
- Transaction history
- Payment method management

#### Key Screens
- `WalletScreen` - Wallet overview
- `AddCreditScreen` - Add money to wallet
- `TransactionHistoryScreen` - Payment history
- `PaymentMethodsScreen` - Manage payment methods

### 5. Real-time Features

#### Features
- WebSocket-based real-time updates
- Live charging progress
- Station status updates
- Balance updates
- Push notifications

#### Key Components
- `WebSocketService` - WebSocket connection management
- `RealtimeController` - Real-time data controller
- `RealtimeWidgets` - Real-time UI components

---

## 🔌 API Integration

### API Client Setup

The app uses **Dio** for HTTP requests with the following configuration:

```dart
// API client configuration
class ApiClient {
  static final Dio _dio = Dio();
  
  static void configure() {
    _dio.options.baseUrl = Environment().url();
    _dio.options.connectTimeout = Duration(seconds: 30);
    _dio.options.receiveTimeout = Duration(seconds: 30);
    
    // Add interceptors
    _dio.interceptors.add(PrettyDioLogger());
    _dio.interceptors.add(AuthInterceptor());
  }
}
```

### Authentication

```dart
// Login example
final response = await _dio.post('/login', data: {
  'email': email,
  'password': password,
});

// Token storage
await StorageClient().setString('auth_token', response.data['token']);
```

### API Endpoints

#### Authentication
- `POST /login` - User login
- `POST /register` - User registration
- `POST /verify-otp` - OTP verification
- `POST /forgot-password` - Password reset

#### Stations
- `GET /stations` - Get all stations
- `GET /stations/{id}` - Get station details
- `GET /stations/nearby` - Get nearby stations

#### Charging
- `POST /charging/start` - Start charging session
- `POST /charging/stop` - Stop charging session
- `GET /charging/sessions` - Get user sessions

#### Wallet
- `GET /wallet/balance` - Get wallet balance
- `POST /wallet/add-credit` - Add credit to wallet
- `GET /wallet/transactions` - Get transaction history

---

## 🌐 WebSocket Real-time Features

### WebSocket Setup

The app uses WebSocket for real-time communication:

```dart
class WebSocketService {
  WebSocketChannel? _channel;
  
  Future<void> connect() async {
    final token = await StorageClient().getString('auth_token');
    final url = '${Environment().webSocketUrl()}?token=$token';
    
    _channel = WebSocketChannel.connect(Uri.parse(url));
    
    _channel!.stream.listen(
      (data) => _handleMessage(data),
      onError: (error) => _handleError(error),
      onDone: () => _handleDisconnection(),
    );
  }
}
```

### Real-time Message Types

#### Station Updates
```json
{
  "type": "station_status_update",
  "data": {
    "station_id": 1,
    "status": "Available",
    "connectors": [
      {
        "id": 1,
        "status": "Available",
        "power": 22.0
      }
    ]
  }
}
```

#### Charging Progress
```json
{
  "type": "charging_progress",
  "data": {
    "session_id": "session_123",
    "energy_consumed": 15.5,
    "cost": 25.75,
    "battery_level": 85,
    "status": "Charging"
  }
}
```

#### Balance Updates
```json
{
  "type": "balance_update",
  "data": {
    "user_id": 123,
    "new_balance": 150.00,
    "transaction_type": "deduction",
    "amount": 25.75
  }
}
```

### Real-time UI Components

#### RealtimeStatusIndicator
```dart
RealtimeStatusIndicator(
  stationId: 1,
  connectorId: 5,
  showConnectionStatus: true,
  showChargingProgress: true,
)
```

#### RealtimeBalanceWidget
```dart
RealtimeBalanceWidget()
```

#### RealtimeChargingProgressWidget
```dart
RealtimeChargingProgressWidget()
```

---

## 🧪 Testing

### Test Structure

```
test/
├── domain/          # Domain layer tests
├── presentation/    # Presentation layer tests
└── integration/     # Integration tests
```

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/presentation/auth_test.dart

# Run tests with coverage
flutter test --coverage
```

### Test Examples

#### Unit Test Example
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:megaplug/domain/entities/user.dart';

void main() {
  group('User Entity Tests', () {
    test('should create user with valid data', () {
      final user = User(
        id: 1,
        name: 'John Doe',
        email: 'john@example.com',
      );
      
      expect(user.id, 1);
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
    });
  });
}
```

#### Widget Test Example
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:megaplug/presentation/auth/login_screen.dart';

void main() {
  testWidgets('Login screen should have email and password fields', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginScreen()));
    
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
```

### Integration Testing

The app includes several integration test scripts:

- `test_mobile_websocket_realtime.dart` - WebSocket functionality testing
- `test_websocket_connection.dart` - Basic WebSocket connection testing
- `test_mysql_integration.dart` - MySQL integration testing

---

## 🚀 Deployment

### Android Deployment

#### 1. Generate Signed APK

```bash
# Generate keystore (first time only)
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Build release APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

#### 2. Configure Signing

Update `android/app/build.gradle`:

```gradle
android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### iOS Deployment

#### 1. Configure Code Signing

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select the Runner target
3. Go to Signing & Capabilities
4. Select your development team
5. Enable Automatically manage signing

#### 2. Build for Release

```bash
# Build iOS app
flutter build ios --release

# Archive for App Store
flutter build ipa --release
```

### Environment-Specific Builds

#### Development Build
```bash
flutter build apk --flavor development --target lib/main_development.dart
```

#### Staging Build
```bash
flutter build apk --flavor staging --target lib/main_staging.dart
```

#### Production Build
```bash
flutter build apk --flavor production --target lib/main_production.dart
```

---

## 🔧 Troubleshooting

### Common Issues

#### 1. Build Issues

**Problem**: `Gradle build failed`
**Solution**: 
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

#### 2. WebSocket Connection Issues

**Problem**: WebSocket connection fails
**Solution**:
- Check network connectivity
- Verify WebSocket URL in environment configuration
- Ensure authentication token is valid
- Check firewall settings

#### 3. API Connection Issues

**Problem**: API requests fail
**Solution**:
- Verify API base URL in environment configuration
- Check network connectivity
- Ensure authentication token is valid
- Check server status

#### 4. Firebase Issues

**Problem**: Firebase initialization fails
**Solution**:
- Verify `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
- Check Firebase project configuration
- Ensure Firebase dependencies are properly installed

#### 5. Location Permission Issues

**Problem**: Location services not working
**Solution**:
- Check permission declarations in AndroidManifest.xml and Info.plist
- Request location permissions at runtime
- Verify device location services are enabled

### Debug Tools

#### 1. Flutter Inspector
```bash
flutter run --debug
# Open Flutter Inspector in IDE
```

#### 2. Network Logging
```dart
// Enable Dio logging
_dio.interceptors.add(PrettyDioLogger(
  requestHeader: true,
  requestBody: true,
  responseBody: true,
  responseHeader: false,
  error: true,
  compact: true,
));
```

#### 3. WebSocket Debugging
```dart
// Add WebSocket message logging
_channel!.stream.listen(
  (data) {
    print('WebSocket received: $data');
    _handleMessage(data);
  },
);
```

---

## 📚 Development Guidelines

### Code Style

#### 1. Naming Conventions
- **Classes**: PascalCase (e.g., `UserController`)
- **Variables**: camelCase (e.g., `userName`)
- **Constants**: UPPER_SNAKE_CASE (e.g., `API_BASE_URL`)
- **Files**: snake_case (e.g., `user_controller.dart`)

#### 2. File Organization
- Group related files in directories
- Use descriptive file names
- Keep files focused on single responsibility

#### 3. Documentation
- Document public APIs
- Use meaningful variable names
- Add comments for complex logic

### Architecture Guidelines

#### 1. Clean Architecture
- Separate concerns into layers
- Use dependency injection
- Implement repository pattern
- Keep business logic in domain layer

#### 2. State Management
- Use GetX controllers for screen logic
- Keep controllers focused and lightweight
- Use reactive programming patterns
- Dispose resources properly

#### 3. Error Handling
- Implement proper error handling
- Use try-catch blocks for async operations
- Provide user-friendly error messages
- Log errors for debugging

### Performance Guidelines

#### 1. Memory Management
- Dispose controllers and streams
- Use `const` constructors where possible
- Avoid memory leaks in listeners
- Use `AutomaticKeepAliveClientMixin` for expensive widgets

#### 2. Network Optimization
- Implement request caching
- Use pagination for large datasets
- Optimize image loading
- Implement offline support

#### 3. UI Performance
- Use `ListView.builder` for large lists
- Implement lazy loading
- Optimize widget rebuilds
- Use `RepaintBoundary` for complex widgets

### Security Guidelines

#### 1. Data Protection
- Encrypt sensitive data
- Use secure storage for tokens
- Implement proper authentication
- Validate user inputs

#### 2. Network Security
- Use HTTPS for API calls
- Implement certificate pinning
- Validate server responses
- Use secure WebSocket connections

#### 3. Code Security
- Don't hardcode sensitive information
- Use environment variables
- Implement proper error handling
- Regular security audits

---

## 📞 Support & Resources

### Documentation Links
- [Flutter Documentation](https://docs.flutter.dev/)
- [GetX Documentation](https://github.com/jonataslaw/getx)
- [Dio Documentation](https://pub.dev/packages/dio)
- [Google Maps Flutter](https://pub.dev/packages/google_maps_flutter)

### Internal Resources
- [SRS Document](./MegaPlug_SRS_Document.md)
- [WebSocket Integration Guide](./WEBSOCKET_INTEGRATION_GUIDE.md)
- [MySQL Migration Guide](./MYSQL_MIGRATION_GUIDE.md)

### Contact Information
- **Development Team**: [Team Contact]
- **Technical Support**: [Support Contact]
- **Project Repository**: [Repository URL]

---

## 🎉 Conclusion

This comprehensive onboarding guide provides everything you need to understand, set up, and work with the MegaPlug Mobile App. The application is built with modern Flutter practices, clean architecture, and real-time capabilities to provide an excellent user experience for EV charging management.

### Key Takeaways

1. **Modern Architecture**: Clean Architecture with GetX state management
2. **Real-time Features**: WebSocket-based real-time updates
3. **Cross-platform**: Single codebase for iOS and Android
4. **Comprehensive Features**: Authentication, charging, payments, and more
5. **Scalable Design**: Modular structure for easy maintenance and expansion

### Next Steps

1. **Set up your development environment** following the installation guide
2. **Explore the codebase** using the project structure documentation
3. **Run the application** and test the features
4. **Review the API integration** and WebSocket setup
5. **Start developing** new features or improvements

Happy coding! 🚀

---

**Document Version**: 1.0  
**Last Updated**: December 2024  
**Maintained By**: MegaPlug Development Team
