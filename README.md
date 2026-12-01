# 🍛 Swaad - Food Delivery App

A complete food delivery app built with **Flutter** and **Firebase**: live order tracking, Razorpay payments (test mode) and an admin panel.

**🔗 Live demo:** https://food-delievery-app-f162c.web.app

Designed and built by **Er. Saloni Verma**.

## ✨ Features

- Splash screen, onboarding, email/password and Google sign-in
- Home with offers, categories, trending dishes, search and filters
- Dish detail with Hero animation, cart with coupons, GST and free-delivery progress
- Checkout with saved addresses, Cash on Delivery and Razorpay (test mode)
- **Live order tracking** (Placed, Preparing, Out for delivery, Delivered) using Firestore snapshots
- Profile, saved addresses, favourites
- **Admin panel**: manage dishes and update order status
- Light and dark mode, shimmer loading, no-internet banner
- Firestore Security Rules (role-based access)

## 🛠 Tech Stack

| Technology | Why |
|---|---|
| Flutter (Dart) | One codebase for Android and web, smooth animations |
| Provider | Simple, readable state management |
| Firebase Auth | Email and Google login |
| Cloud Firestore | Real-time database, powers live tracking |
| Firebase Hosting | Live web deployment |
| Razorpay | Payments (test mode) |
| connectivity_plus | Offline detection |

## 📸 Screenshots

| Home | Dish detail | Cart |
|---|---|---|
| <img src="screenshots/home.png" width="240"> | <img src="screenshots/detail.png" width="240"> | <img src="screenshots/cart.png" width="240"> |

| Checkout | Live tracking | Admin panel |
|---|---|---|
| <img src="screenshots/checkout.png" width="240"> | <img src="screenshots/tracking.png" width="240"> | <img src="screenshots/admin.png" width="240"> |

## 🚀 Run locally

1. Clone the repo and run `flutter pub get`
2. Create your own Firebase project and run `flutterfire configure`
3. Enable Email/Password and Google sign-in, and create a Firestore database
4. Add your Razorpay **test** key in `lib/utils/payment_config.dart`
5. Run `flutter run`

> Firebase config files and signing keys are not included in this repo.

## 📝 Notes

- Razorpay runs in test mode and works on Android only.
- In production, orders and payment verification should be handled on a server (Cloud Functions).