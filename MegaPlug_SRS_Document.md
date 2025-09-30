# Software Requirements Specification (SRS)
## MegaPlug - Mobile Application

**Document Version:** 1.0  
**Date:** September 2025  
**Project:** MegaPlug Mobile App (iOS/Android)  

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Overall Description](#2-overall-description)
3. [System Features](#3-system-features)
4. [User Stories](#4-user-stories)
5. [Use Cases](#5-use-cases)
6. [Sprint Planning](#6-sprint-planning)
7. [Technical Architecture](#7-technical-architecture)
8. [Non-Functional Requirements](#8-non-functional-requirements)

---

## 1. Introduction

### 1.1 Purpose
This document provides a comprehensive Software Requirements Specification for the MegaPlug Electric Vehicle (EV) charging mobile application, focusing specifically on iOS and Android development.

### 1.2 Scope
MegaPlug Mobile App is a cross-platform Flutter application that enables EV owners to:
- Find and locate charging stations
- Start and stop charging sessions
- Manage digital wallet and payments
- Track charging history
- Receive real-time notifications
- Rate and review charging stations

### 1.3 Definitions and Acronyms
- **EV**: Electric Vehicle
- **API**: Application Programming Interface
- **QR**: Quick Response (code)
- **OTP**: One-Time Password
- **FCM**: Firebase Cloud Messaging
- **RFID**: Radio Frequency Identification

### 1.4 References
- Flutter Framework Documentation
- Firebase Documentation
- Google Maps API Documentation
- PayMob Payment Gateway Documentation

---

## 2. Overall Description

### 2.1 Product Perspective
MegaPlug Mobile App is a Flutter-based cross-platform application that connects to:
- **Backend API**: RESTful API service for data management
- **Firebase Services**: Real-time database and push notifications
- **Google Maps API**: Location services and navigation
- **PayMob Gateway**: Payment processing integration

### 2.2 Product Functions
The system provides the following core functionalities:
1. User authentication and profile management
2. Charging station discovery and navigation
3. QR code-based charging initiation
4. Real-time charging session monitoring
5. Digital wallet and payment processing
6. Notification system
7. Review and rating system

### 2.3 User Classes and Characteristics
- **EV Owners**: Primary users who need to charge their vehicles using the mobile app

### 2.4 Operating Environment
- **Mobile Platforms**: iOS 12.0+, Android API 21+
- **Flutter Framework**: 3.6.1+
- **Backend**: Cloud-based infrastructure with RESTful API

---

## 3. System Features

### 3.1 User Authentication & Profile Management
- User registration with email/phone verification
- Login/logout functionality
- Password reset via OTP
- Profile editing with image upload
- Account deletion

### 3.2 Charging Station Management
- Real-time station discovery via Google Maps
- Station search and filtering
- Station status monitoring (available, occupied, offline)
- Connector type filtering (Type 1, Type 2, CCS, CHAdeMO)
- Charging power filtering
- Station details and reviews

### 3.3 Charging Session Management
- QR code scanning for station identification
- Charging session initiation
- Real-time session monitoring via Firebase
- Session termination
- Charging history tracking

### 3.4 Wallet & Payment System
- Digital wallet management
- Balance checking
- Credit addition via PayMob integration
- Transaction history
- Payment method management

### 3.5 Notification System
- Push notifications via Firebase Cloud Messaging
- Charging session updates
- Payment confirmations
- System announcements
- Notification history

### 3.6 Review & Rating System
- Station rating and review submission
- Review history
- Average rating display

---

## 4. User Stories

### 4.1 Authentication & Onboarding

**US-001: User Registration**
- **As a** new EV owner
- **I want to** create an account with my email/phone
- **So that** I can access the charging services

**US-002: User Login**
- **As a** registered user
- **I want to** log in with my credentials
- **So that** I can access my account and charging services

**US-003: Password Reset**
- **As a** user who forgot my password
- **I want to** reset my password via OTP
- **So that** I can regain access to my account

**US-004: Profile Management**
- **As a** user
- **I want to** edit my profile information and upload a photo
- **So that** I can keep my account information up to date

### 4.2 Station Discovery & Navigation

**US-005: Find Nearby Stations**
- **As an** EV owner
- **I want to** see charging stations near my location
- **So that** I can find the nearest available charging point

**US-006: Search Stations**
- **As an** EV owner
- **I want to** search for stations by name or location
- **So that** I can find specific charging stations

**US-007: Filter Stations**
- **As an** EV owner
- **I want to** filter stations by connector type, power, and status
- **So that** I can find stations compatible with my vehicle

**US-008: View Station Details**
- **As an** EV owner
- **I want to** see detailed information about a station
- **So that** I can make an informed decision about charging

**US-009: Navigate to Station**
- **As an** EV owner
- **I want to** get directions to a charging station
- **So that** I can easily reach the station

### 4.3 Charging Session Management

**US-010: Scan QR Code**
- **As an** EV owner
- **I want to** scan a QR code at the charging station
- **So that** I can initiate a charging session

**US-011: Start Charging**
- **As an** EV owner
- **I want to** start charging my vehicle
- **So that** I can charge my EV battery

**US-012: Monitor Charging Session**
- **As an** EV owner
- **I want to** see real-time charging progress
- **So that** I can track my charging session

**US-013: Stop Charging**
- **As an** EV owner
- **I want to** stop charging when complete
- **So that** I can end my session and free up the station

**US-014: View Charging History**
- **As an** EV owner
- **I want to** see my past charging sessions
- **So that** I can track my charging patterns and costs

### 4.4 Wallet & Payment Management

**US-015: Check Wallet Balance**
- **As an** EV owner
- **I want to** check my wallet balance
- **So that** I can see how much credit I have available

**US-016: Add Credit to Wallet**
- **As an** EV owner
- **I want to** add money to my wallet
- **So that** I can pay for charging sessions

**US-017: View Transaction History**
- **As an** EV owner
- **I want to** see my payment and charging transaction history
- **So that** I can track my spending and usage

**US-018: Manage Payment Methods**
- **As an** EV owner
- **I want to** add and manage my payment methods
- **So that** I can easily add credit to my wallet

### 4.5 Notifications & Communication

**US-019: Receive Charging Notifications**
- **As an** EV owner
- **I want to** receive notifications about my charging session
- **So that** I can stay informed about the progress

**US-020: Receive Payment Notifications**
- **As an** EV owner
- **I want to** receive notifications about payments
- **So that** I can confirm successful transactions

**US-021: View Notification History**
- **As an** EV owner
- **I want to** see my notification history
- **So that** I can review past notifications

### 4.6 Reviews & Ratings

**US-022: Rate Charging Station**
- **As an** EV owner
- **I want to** rate and review charging stations
- **So that** I can help other users make informed decisions

**US-023: View Station Reviews**
- **As an** EV owner
- **I want to** see reviews and ratings for stations
- **So that** I can choose the best charging stations

---

## 5. Use Cases

### 5.1 UC-001: User Registration and Onboarding

**Primary Actor:** New User  
**Goal:** Create a new account and complete onboarding

**Preconditions:** User has downloaded the app

**Main Flow:**
1. User opens the app
2. System displays onboarding screens
3. User taps "Create Account"
4. User enters email/phone and password
5. System validates input
6. System sends OTP to user's email/phone
7. User enters OTP
8. System verifies OTP
9. System creates user account
10. System redirects to home screen

**Alternative Flows:**
- 6a. OTP verification fails → System shows error message
- 7a. User requests OTP resend → System sends new OTP

**Postconditions:** User account created and user logged in

### 5.2 UC-002: Find and Navigate to Charging Station

**Primary Actor:** EV Owner  
**Goal:** Locate and navigate to a suitable charging station

**Preconditions:** User is logged in and has location permissions

**Main Flow:**
1. User opens the app
2. System displays map with nearby stations
3. User can search or filter stations
4. User selects a station
5. System shows station details
6. User taps "Navigate"
7. System opens navigation app with directions

**Alternative Flows:**
- 3a. No stations found → System shows "No stations available" message
- 6a. Navigation app not available → System shows address for manual navigation

**Postconditions:** User has directions to selected station

### 5.3 UC-003: Initiate Charging Session

**Primary Actor:** EV Owner  
**Goal:** Start charging the vehicle at a station

**Preconditions:** User is at a charging station with sufficient wallet balance

**Main Flow:**
1. User opens the app
2. User navigates to Charge screen
3. User scans QR code at station
4. System validates QR code
5. System shows station details and connector info
6. User confirms charging parameters
7. User swipes to start charging
8. System initiates charging session
9. System shows charging progress screen

**Alternative Flows:**
- 4a. Invalid QR code → System shows error message
- 6a. Insufficient balance → System prompts to add credit
- 8a. Charging initiation fails → System shows error and retry option

**Postconditions:** Charging session started and monitored

### 5.4 UC-004: Monitor and End Charging Session

**Primary Actor:** EV Owner  
**Goal:** Monitor charging progress and end session when complete

**Preconditions:** Charging session is active

**Main Flow:**
1. System displays real-time charging progress
2. User can see charging status, energy delivered, and cost
3. When charging is complete or user wants to stop
4. User taps "Stop Charging"
5. System confirms stop action
6. System terminates charging session
7. System processes payment
8. System shows session summary

**Alternative Flows:**
- 5a. User cancels stop action → Charging continues
- 7a. Payment processing fails → System shows error and retry option

**Postconditions:** Charging session ended and payment processed

### 5.5 UC-005: Add Credit to Wallet

**Primary Actor:** EV Owner  
**Goal:** Add money to digital wallet for charging payments

**Preconditions:** User is logged in

**Main Flow:**
1. User navigates to Wallet screen
2. User taps "Add Credit"
3. User enters amount to add
4. User selects payment method
5. System processes payment via PayMob
6. System confirms successful payment
7. System updates wallet balance
8. System shows transaction confirmation

**Alternative Flows:**
- 5a. Payment fails → System shows error message
- 5b. User cancels payment → System returns to wallet screen

**Postconditions:** Wallet balance updated with new credit

### 5.6 UC-006: Rate and Review Station

**Primary Actor:** EV Owner  
**Goal:** Provide feedback about charging station experience

**Preconditions:** User has completed a charging session

**Main Flow:**
1. System prompts user to rate station after session
2. User selects rating (1-5 stars)
3. User optionally adds written review
4. User submits review
5. System saves review
6. System shows thank you message

**Alternative Flows:**
- 2a. User skips rating → System allows user to rate later
- 4a. Review submission fails → System shows error and retry option

**Postconditions:** Station review and rating saved

---

## 6. Sprint Planning (16 Weeks - 1 Week per Sprint)

### Sprint 1: Project Setup & Architecture
**Sprint Goal:** Establish Flutter project foundation and core architecture

**Tasks:**
- Initialize Flutter project with proper structure
- Set up Clean Architecture with Repository pattern
- Configure GetX for state management
- Set up environment configuration (local, dev, staging, production)
- Create basic navigation structure
- Set up dependency injection

**Deliverables:**
- Flutter project with Clean Architecture
- Environment configuration system
- Basic navigation setup
- Dependency injection framework

### Sprint 2: Authentication Foundation
**Sprint Goal:** Implement core authentication infrastructure

**Tasks:**
- Create authentication repository and API client
- Implement login/register API integration
- Set up local storage for user data
- Create authentication state management
- Implement token management
- Set up API client with Dio

**Deliverables:**
- Authentication API integration
- Local storage system
- Token management
- API client setup

### Sprint 3: Login & Registration UI
**Sprint Goal:** Create user authentication screens

**Tasks:**
- Design and implement login screen
- Create registration screen
- Implement form validation
- Add loading states and error handling
- Create responsive UI components
- Implement navigation between auth screens

**Deliverables:**
- Login screen with validation
- Registration screen
- Form validation system
- Error handling UI

### Sprint 4: OTP Verification & Password Reset
**Sprint Goal:** Complete authentication flow with OTP and password reset

**Tasks:**
- Implement OTP verification screen
- Create password reset flow
- Add OTP resend functionality
- Implement password reset API integration
- Create success/error states
- Add timer for OTP resend

**Deliverables:**
- OTP verification system
- Password reset functionality
- Complete authentication flow

### Sprint 5: Onboarding & Splash Screen
**Sprint Goal:** Create app onboarding and splash screen

**Tasks:**
- Design and implement splash screen
- Create onboarding screens with animations
- Implement skip functionality
- Add app introduction content
- Set up automatic navigation logic
- Implement first-time user detection

**Deliverables:**
- Animated splash screen
- Onboarding flow
- First-time user experience

### Sprint 6: Home Screen & Navigation
**Sprint Goal:** Create main app navigation and home screen

**Tasks:**
- Implement bottom navigation bar
- Create home screen layout
- Set up page controllers
- Implement tab switching logic
- Add app bar with branding
- Create responsive layout

**Deliverables:**
- Bottom navigation system
- Home screen layout
- Tab navigation functionality

### Sprint 7: Google Maps Integration
**Sprint Goal:** Integrate Google Maps for station discovery

**Tasks:**
- Set up Google Maps API
- Implement map view with markers
- Add location permissions handling
- Create custom map markers
- Implement map clustering
- Add map type switching

**Deliverables:**
- Interactive Google Maps
- Custom station markers
- Map clustering functionality

### Sprint 8: Station Discovery & List View
**Sprint Goal:** Implement station discovery and list functionality

**Tasks:**
- Create station list view
- Implement station data fetching
- Add pull-to-refresh functionality
- Create station card components
- Implement station status indicators
- Add loading and empty states

**Deliverables:**
- Station list with cards
- Real-time station data
- Pull-to-refresh functionality

### Sprint 9: Station Search & Filtering
**Sprint Goal:** Add search and filtering capabilities

**Tasks:**
- Implement search functionality
- Create filter modal/screen
- Add connector type filtering
- Implement power level filtering
- Add status filtering
- Create filter reset functionality

**Deliverables:**
- Station search system
- Advanced filtering options
- Filter management UI

### Sprint 10: Station Details & Navigation
**Sprint Goal:** Create station details and navigation features

**Tasks:**
- Design station detail screen
- Implement navigation to station
- Add station information display
- Create reviews section
- Implement station rating display
- Add contact information

**Deliverables:**
- Comprehensive station details
- Navigation integration
- Station information display

### Sprint 11: QR Code Scanning
**Sprint Goal:** Implement QR code scanning for charging

**Tasks:**
- Integrate mobile scanner package
- Create QR scanner UI
- Implement camera permissions
- Add scanning overlay and guidance
- Handle scan results
- Create scan error handling

**Deliverables:**
- QR code scanning functionality
- Camera integration
- Scan result processing

### Sprint 12: Charging Session Management
**Sprint Goal:** Implement charging session start/stop functionality

**Tasks:**
- Create charging session flow
- Implement session start API
- Add session confirmation UI
- Create swipe-to-confirm interaction
- Implement session stop functionality
- Add session status management

**Deliverables:**
- Charging session initiation
- Session confirmation flow
- Session termination

### Sprint 13: Real-time Charging Monitoring
**Sprint Goal:** Implement real-time charging session monitoring

**Tasks:**
- Set up WebSocket connection for real-time data
- Create real-time session monitoring
- Implement charging progress UI
- Add session statistics display
- Create session completion handling
- Implement session notifications

**Deliverables:**
- WebSocket-based real-time charging monitoring
- Progress tracking UI
- Session completion handling

### Sprint 14: Wallet & Payment Integration
**Sprint Goal:** Implement digital wallet and payment system

**Tasks:**
- Integrate PayMob payment gateway
- Create wallet balance display
- Implement add credit functionality
- Create payment flow UI
- Add transaction history
- Implement payment notifications

**Deliverables:**
- Digital wallet system
- Payment processing
- Transaction history

### Sprint 15: Notifications & Reviews
**Sprint Goal:** Implement notification system and review functionality

**Tasks:**
- Set up Firebase Cloud Messaging
- Implement push notifications
- Create notification management
- Add review and rating system
- Implement notification history
- Create review submission flow

**Deliverables:**
- Push notification system
- Review and rating functionality
- Notification management

### Sprint 16: Testing, Polish & App Store Preparation
**Sprint Goal:** Final testing, optimization, and app store preparation

**Tasks:**
- Comprehensive testing (unit, integration, UI)
- Performance optimization
- Bug fixes and refinements
- UI/UX polish
- App store assets creation
- Final deployment preparation

**Deliverables:**
- Production-ready mobile app
- Complete test coverage
- App store assets
- Deployment-ready build

---

## 7. Technical Architecture

### 7.1 Mobile Application (Flutter)
- **Framework:** Flutter 3.6.1+
- **State Management:** GetX
- **Architecture:** Clean Architecture with Repository Pattern
- **Local Storage:** GetStorage
- **HTTP Client:** Dio
- **Maps:** Google Maps Flutter
- **QR Scanner:** Mobile Scanner
- **Notifications:** Firebase Cloud Messaging
- **Payment:** PayMob Integration
- **Real-time Data:** WebSocket
- **Error Tracking:** Firebase Crashlytics

### 7.2 Project Structure
```
lib/
├── config/           # Configuration files
├── data/            # Data layer (repositories, API responses)
├── domain/          # Domain layer (entities, repositories)
├── presentation/    # Presentation layer (screens, controllers)
└── widgets/         # Reusable UI components
```

### 7.3 Key Dependencies
- **get:** State management and navigation
- **dio:** HTTP client for API calls
- **google_maps_flutter:** Maps integration
- **mobile_scanner:** QR code scanning
- **firebase_core:** Firebase integration
- **firebase_messaging:** Push notifications
- **web_socket_channel:** WebSocket connection
- **flutter_paymob_egypt:** Payment processing
- **get_storage:** Local storage
- **geolocator:** Location services

### 7.4 Third-party Integrations
- **Google Maps API:** Location services and navigation
- **Firebase:** Push notifications
- **WebSocket:** Real-time data communication
- **PayMob:** Payment processing
- **Firebase Crashlytics:** Error tracking

---

## 8. Non-Functional Requirements

### 8.1 Performance Requirements
- App startup time: < 3 seconds
- API response time: < 2 seconds
- Real-time updates: < 1 second latency
- Offline capability: Basic functionality without internet

### 8.2 Security Requirements
- Secure API communication (HTTPS)
- JWT token-based authentication
- Encrypted local storage
- PCI DSS compliance for payments
- Regular security audits

### 8.3 Usability Requirements
- Intuitive user interface
- Support for Arabic and English languages
- Accessibility compliance (WCAG 2.1)
- Consistent design across platforms

### 8.4 Reliability Requirements
- 99.9% uptime for critical services
- Graceful error handling
- Automatic retry mechanisms
- Data backup and recovery

### 8.5 Scalability Requirements
- Support for 10,000+ concurrent users
- Horizontal scaling capability
- Efficient database queries
- CDN for static assets

---

## Conclusion

This SRS document provides a comprehensive overview of the MegaPlug EV charging mobile application, including detailed user stories, use cases, and sprint planning. The mobile app is designed to provide a seamless experience for EV owners while maintaining high standards for security, performance, and usability.

The development approach follows agile methodologies with 16 one-week sprints over 16 weeks, ensuring iterative delivery and continuous feedback integration. The technical architecture leverages Flutter and modern technologies to provide a robust, cross-platform mobile solution.

### Development Timeline Summary
- **Total Duration:** 16 weeks
- **Sprint Duration:** 1 week each
- **Platform:** iOS and Android (Flutter)
- **Architecture:** Clean Architecture with GetX
- **Key Features:** Authentication, Station Discovery, Charging Management, Wallet, Notifications, Reviews

---

**Document Prepared By:** Michael Samuel  
**Review Date:** September 2025  
**Next Review:** October 2025
