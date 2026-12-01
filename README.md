# SkyBook — SwiftUI Flight Booking App (CSE 3218 Mini Project)

A clean, student-friendly **SwiftUI (iOS 16+)** flight booking application with **Role-Based Authentication (Passenger & Admin)**, **JSON Parsing (`Codable` + `URLSession` with local fallback)**, and **Firebase Authentication + Real-Time Cloud Firestore CRUD**.

---

## Features by Role

### Passenger (`User` Login)
- **Sign Up / Sign In / Sign Out** via Firebase Authentication (Email & Password).
- **Explore Flights**: Browse flights parsed from JSON (`flights.json` / remote JSON) merged with live Admin flights from Firestore.
- **Search & Filter**: Live search bar + modal **Filter Sheet** (`@Binding` for origin airport, max price slider, direct-only toggle, and sorting).
- **Book a Flight**: View itinerary details, pick cabin class (`Economy` / `Business` / `First Class`), choose a seat on an interactive **Seat Map** (`@Binding`), toggle extras, apply promo code `SKY10`, and save directly to Firestore.
- **Digital Boarding Pass**: Displays PNR reference code, route, seat, cabin class, status badge, and barcode.
- **My Trips (Firestore CRUD)**: Real-time list of your bookings — tap to open Boarding Pass, swipe **Edit** to update passenger/seat/cabin, or swipe **Cancel** to delete.

### Admin (`Admin` Login)
- **Admin Dashboard**: Live KPI overview cards (Total Flights, Total Bookings, Checked-In Passengers, Total Revenue) + recent passenger bookings.
- **Manage Flights (Firestore CRUD)**: Add new flights, edit existing flight prices/seats/status (`On Time`, `Delayed`, `Cancelled`), or delete custom flights — updates sync live to Passengers!
- **All Passenger Bookings**: Real-time view of every passenger's booking with status filtering (`All`, `Confirmed`, `Checked In`, `Cancelled`), swipe right to **Check In**, swipe left to **Cancel** or **Delete**, and tap to view Boarding Pass.

---

## Running on Codemagic (60-Minute macOS Xcode Session)

This repository is structured in Codemagic's native iOS root layout (`codemagic.yaml`, `SkyBook.xcodeproj`, and `SkyBook/` at the repository root) and includes two workflows configured with `max_build_duration: 60` on `mac_mini_m2`:

1. In [Codemagic](https://codemagic.io/), add this GitHub repository (`britto007/mobile_project`).
2. Click **Start new build** → choose **`SkyBook 60-Min Interactive Session (Xcode + Simulator)`**.
3. Check **Enable SSH/VNC access** and start the build.
4. Once `firebase-ios-sdk` resolves and the Simulator build completes, click **Explore build machine via SSH or VNC/RDP client** and connect with a VNC viewer (such as RealVNC Viewer).
5. Open `$CM_BUILD_DIR/SkyBook.xcodeproj` in Xcode and press **`Cmd + R`** to run **SkyBook** on the iOS Simulator for up to **60 minutes**.
   - *Tip*: Click **Cancel build** in Codemagic when you finish early so you don't consume extra build minutes.

---

## Step-by-Step Local Xcode Setup (macOS)

### 1. Open the Project in Xcode
1. Clone this repository on your Mac.
2. Double-click `SkyBook.xcodeproj` at the repository root to open it in **Xcode 15 / 16**.
3. Wait 1–2 minutes while Xcode's **Swift Package Manager (SPM)** resolves `firebase-ios-sdk` (`FirebaseCore`, `FirebaseAuth`, `FirebaseFirestore`).
   - *Using Xcode 15?* If SPM asks for Xcode 16 on Firebase v11, open the **SkyBook** project settings → **Package Dependencies** → double-click `firebase-ios-sdk` and change the minimum version to `10.29.0`.
4. Press **`Cmd + R`** to run on an iOS 16+ Simulator.
   - Before adding Firebase credentials, the app launches safely without crashing and offers **Passenger Demo** and **Admin Demo** buttons on the login screen!

### 2. Connect Your Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/) and click **Add Project**.
2. Register an **iOS App** using Bundle Identifier:
   ```text
   com.cse3218.SkyBook
   ```
3. Download **`GoogleService-Info.plist`**.
4. Drag `GoogleService-Info.plist` into the `SkyBook/SkyBook/` folder inside Xcode's Project Navigator (check **"Copy items if needed"** and ensure the **`SkyBook`** target is checked).
5. In Firebase Console:
   - Go to **Build → Authentication → Get Started → Sign-in method** and enable **Email/Password**.
   - Go to **Build → Firestore Database → Create database** and start in **Test mode**.
6. Re-run (`Cmd + R`) — the app automatically detects `GoogleService-Info.plist` and switches to **Firebase Live** mode!

---

## 2-Minute Lab Demo Script

1. **Passenger Sign Up & JSON Parsing**:
   - Switch to **Sign Up**, enter name/email/password, and create a Passenger account (saved to Firebase Auth + Firestore `users/{uid}`).
   - Show the 10 flights loaded from `flights.json`, search `"Dubai"`, and open the **Filter Sheet** (`@Binding`).
2. **NavigationStack & Booking (Firestore CREATE)**:
   - Tap a flight → change Cabin Class → tap **Select Seat & Book** → pick seat `3A` on the Seat Map → enter promo code `SKY10` → tap **Confirm & Save Booking** → show the generated **Boarding Pass** and verify the new document in Firebase Console under `bookings`.
3. **Passenger Edit & Cancel (Firestore UPDATE & DELETE)**:
   - Open **My Trips**, swipe left → **Edit** to change seat or cabin class (watch Firestore update live).
4. **Admin Login & Management**:
   - Open **Profile → Sign Out**, switch to the **Admin** tab, and sign in with the fixed Admin credentials (`username: admin`, `password: admin123`).
   - Show **Dashboard KPIs**, open **Flights** to add a new flight or change a flight's status to `Delayed`, and open **Bookings** to swipe right and **Check In** the passenger's booking!

---

## CSE 3218 Viva Cheat Sheet (Where Every Lab Topic Lives)

| Lab / Course Topic | Concept | Exact File(s) in SkyBook |
| :--- | :--- | :--- |
| **Lab 1: Swift Basics** | Constants (`let`), variables (`var`), optionals (`if let`, `guard let`, `??`) | `AuthViewModel.swift`, `FlightService.swift`, `Booking.swift` (`stableID`) |
| **Lab 1: Control Flow** | Exhaustive `switch` (enums, ranges `0..<120`, tuples + `where`) | `Flight.swift`, `FareHelper.swift` (`automaticDiscountRate`, `haulCategory`) |
| **Lab 1: Loops & Ranges** | `for-in` loops & closed range `1...6` / `0..<28` | `FareHelper.swift` (`sumExtraFees`), `BookingFormView.swift` (`SeatPickerView`), `BoardingPassView.swift` |
| **Lab 1: Functions & Closures** | Default params, tuple return, variadic params (`Double...`), trailing & capturing closures | `FareHelper.swift`, `FlightService.swift`, `FlightViewModel.swift` |
| **Lab 2: Types & Properties** | `struct` (Value) vs `class` (Reference), Stored, Computed, `lazy`, and `static` properties | `Flight.swift` (`static let taxRate`, computed props), `FareHelper.swift` (`lazy var currencyFormatter`), `FlightService.swift` (`lazy var decoder`) |
| **Lab 2: Protocols** | Custom protocol blueprint | `Flight.swift` (`protocol PriceCalculable`) |
| **Lab 2: SwiftUI Elements** | `VStack`, `HStack`, `ZStack`, `LazyVGrid`, `List`, `Form`, `Picker`, `Stepper`, `Toggle`, `Slider`, `DatePicker`, `TabView`, `.sheet`, `.alert`, `.swipeActions` | Across `Views/Auth/`, `Views/User/`, `Views/Admin/`, `Views/Shared/` |
| **Lab 3: State & Navigation** | `@State` vs `@Binding` | `FlightFilterSheet.swift`, `BookingFormView.swift` (`SeatPickerView`) |
| **Lab 3: NavigationStack** | `NavigationStack(path:)`, `NavigationLink(value:)`, `.navigationDestination`, programmatic pop-to-root | `AppRoute.swift`, `FlightListView.swift`, `MyBookingsView.swift`, `AdminBookingsView.swift` |
| **States Management** | `ObservableObject`, `@Published`, `@StateObject`, `@ObservedObject`, `@EnvironmentObject`, `@Environment(\.dismiss)` | `SkyBookApp.swift` (`@StateObject` + `.environmentObject`), `FlightListView.swift` (`@StateObject`), `BookingFormView.swift` & `EditBookingView.swift` & `AddEditFlightView.swift` (`@ObservedObject`), `ContentView.swift` & tabs (`@EnvironmentObject`) |
| **JSON Parsing** | `Codable`, `CodingKeys`, `JSONDecoder`, `.iso8601`, `URLSession` + bundled fallback | `Resources/flights.json`, `Models/Flight.swift`, `Services/FlightService.swift` |
| **Lab 4: Firebase Auth** | `FirebaseApp.configure()`, `Auth.auth()` Sign Up / Sign In / Sign Out + Role Profile | `SkyBookApp.swift`, `ViewModels/AuthViewModel.swift`, `Views/Auth/AuthView.swift` |
| **Lab 4: Firestore CRUD** | `@DocumentID`, `addDocument(from:)`, `addSnapshotListener`, `setData(from:)`, `delete()` | `Models/Booking.swift`, `ViewModels/FirestoreManager.swift`, `MyBookingsView.swift`, `AdminFlightsView.swift`, `AdminBookingsView.swift` |
