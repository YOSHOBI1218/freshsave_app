# FreshSave — Flutter + Firebase Starter

A surplus-food marketplace app (SDG 12) with three CRUD modules matching the
Phase 1 design: **Listings** (vendor), **Reservations** (consumer), and
**Donations** (vendor ↔ shelter).

## What's included

```
lib/
  models/            FoodListing, Reservation, Donation — Firestore (de)serialization
  services/           One CRUD service per collection (listings, reservations, donations)
  screens/
    listings/         List, create, edit, delete/deactivate — vendor side
    reservations/      List, create, reschedule, cancel — consumer side
    donations/         List, create, edit, status updates, delete — vendor↔shelter
    home/               Bottom-nav shell wiring the three modules together
  main.dart            App entry point + Firebase init
  firebase_options.dart  PLACEHOLDER — must be regenerated (see below)
firestore.rules        Security rules scoped per-collection to the owning user
```

Firestore collections used: `listings`, `reservations`, `donations`.

## Setup

1. **Install Flutter** (if you haven't): https://docs.flutter.dev/get-started/install

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Create a Firebase project**
   - Go to https://console.firebase.google.com → Add project
   - Enable **Firestore Database** (start in test mode for development)
   - Enable **Authentication** if you plan to wire up real sign-in (Email/Password
     or Google are the easiest to start with)

4. **Connect the Flutter app to your Firebase project**
   ```bash
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure
   ```
   This overwrites `lib/firebase_options.dart` with your real project's config —
   the current file is only a placeholder and will throw on run until you do this.

5. **Deploy the security rules**
   ```bash
   firebase deploy --only firestore:rules
   ```
   (or paste `firestore.rules` into Console → Firestore → Rules)

6. **Run it**
   ```bash
   flutter run
   ```

## Notes / next steps

- `HomeScreen` currently hardcodes a `demoUserId` so all three CRUD modules are
  browsable without wiring up login first. Swap that for
  `FirebaseAuth.instance.currentUser!.uid` once you add an auth screen.
- The "browse nearby listings" screen for consumers (to reach
  `ReservationFormScreen`) isn't included yet — it's a good next screen to add,
  querying `listings` where `isActive == true`.
- `DonationFormScreen`'s edit path currently only updates status; extend
  `DonationService` with a full `updateDonation()` (mirroring
  `ListingService.updateListing()`) if you need to edit all fields after creation.
- Each service method maps directly to a CRUD action, matching the report's
  screen tables — useful when writing your Phase 2 documentation.
