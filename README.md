# City Bike Race 🏍️

> Production-ready MVP — Flutter · Flame · BLoC · Node.js · Express · MongoDB

A fast-paced, endless motorcycle racing game set in neon-lit city streets. Dodge traffic, collect coins, and climb the global leaderboard across two unique cities: **Tokyo** and **Dubai**.

---

## Architecture overview

```
flutter_city_game/
├── lib/
│   ├── core/
│   │   ├── constants/          # Colors, text styles, game constants
│   │   ├── di/                 # GetIt dependency injection
│   │   ├── router/             # GoRouter navigation
│   │   └── theme/              # Material ThemeData
│   ├── game/
│   │   ├── city_bike_game.dart # FlameGame — main game loop
│   │   └── components/         # PlayerBike, TrafficVehicle, Coin, Road, Background
│   ├── blocs/
│   │   ├── auth/               # AuthBloc
│   │   ├── game/               # GameBloc  ← score, coins, speed, status
│   │   ├── leaderboard/        # LeaderboardBloc
│   │   └── settings/           # SettingsBloc
│   ├── models/                 # UserModel, GameSessionModel, LeaderboardEntryModel
│   ├── repositories/           # AuthRepository, GameRepository, LeaderboardRepository
│   ├── services/               # ApiService, StorageService, AnalyticsService, AdService
│   ├── screens/                # Splash → Home → CitySelection → Game → GameOver → Leaderboard
│   └── widgets/                # PrimaryButton, SecondaryButton, GameHUD, CityCard …
└── backend/
    ├── controllers/            # authController, gameController, leaderboardController
    ├── routes/                 # authRoutes, gameRoutes, leaderboardRoutes
    ├── models/                 # User, GameSession, Leaderboard, Profile
    ├── middleware/             # JWT auth, rate limiter, express-validator
    ├── services/               # tokenService
    ├── config/                 # db.js, logger.js
    └── server.js
```

---

## Quick start — Flutter

### Prerequisites

- Flutter SDK ≥ 3.3
- Android Studio / VS Code
- Physical Android device or emulator

### 1. Create Flutter project skeleton

```bash
flutter create . --org com.yourstudio --project-name city_bike_race
```

> If your workspace already has `pubspec.yaml`, skip this step and just run:

```bash
flutter pub get
```

### 2. Add fonts

Download these Google Fonts and place them in `assets/fonts/`:

| Font                 | URL                                           |
| -------------------- | --------------------------------------------- |
| Orbitron-Regular.ttf | <https://fonts.google.com/specimen/Orbitron>  |
| Orbitron-Bold.ttf    | same                                          |
| RussoOne-Regular.ttf | <https://fonts.google.com/specimen/Russo+One> |

### 3. (Optional) Firebase Analytics

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Then uncomment the Firebase lines in `pubspec.yaml` and `lib/main.dart`.

### 4. Run

```bash
flutter run
```

---

## Quick start — Backend

### Prerequisites

- Node.js ≥ 18
- MongoDB (local or Atlas)

### 1. Install dependencies

```bash
cd backend
npm install
```

### 2. Configure environment

```bash
cp .env.example .env
# Edit .env — set MONGO_URI and a strong JWT_SECRET
```

### 3. Start

```bash
npm run dev      # development (nodemon)
npm start        # production
```

The API will be available at `http://localhost:3000`.

### API Endpoints

| Method | Endpoint                           | Auth | Description                   |
| ------ | ---------------------------------- | ---- | ----------------------------- |
| POST   | `/api/auth/register`               | —    | Register a new account        |
| POST   | `/api/auth/login`                  | —    | Login, returns JWT            |
| GET    | `/api/auth/profile`                | ✅   | Get current user profile      |
| POST   | `/api/game/start`                  | ✅   | Open a game session           |
| POST   | `/api/game/finish`                 | ✅   | Submit score & finish session |
| GET    | `/api/leaderboard/global`          | —    | Global top-50                 |
| GET    | `/api/leaderboard/city?city=tokyo` | —    | City-specific leaderboard     |
| GET    | `/health`                          | —    | Health check                  |

---

## Game controls

| Gesture     | Action             |
| ----------- | ------------------ |
| Swipe left  | Move to left lane  |
| Swipe right | Move to right lane |
| Swipe up    | Speed boost        |
| Swipe down  | Brake              |
| Tap pause   | Pause game         |

---

## Cities

| City  | Theme                                          |
| ----- | ---------------------------------------------- |
| Tokyo | Neon nights, rain effects, cyberpunk buildings |
| Dubai | Desert sunset, wide highways, warm lighting    |

---

## Security

- Passwords are hashed with bcrypt (cost factor 12)
- JWT tokens stored in `FlutterSecureStorage` (encrypted shared preferences)
- Rate limiting per endpoint tier (auth: 20/15min, game: 60/min, leaderboard: 30/min)
- Input validated via `express-validator`
- `helmet()` sets secure HTTP headers
- CORS restricted to configured origins

---

## Development roadmap

| Week | Focus                                                       |
| ---- | ----------------------------------------------------------- |
| 1    | Flutter setup, Flame engine, bike movement, lane system     |
| 2    | Traffic spawning, coins, collision detection, score system  |
| 3    | UI polish, BLoC integration, all screens                    |
| 4    | Backend, leaderboard, AdMob integration, Firebase Analytics |
| 5    | Testing, performance optimisation, Google Play submission   |

---

## Asset sources (free)

- **kenney.nl** — vehicles, road tiles, effects
- **opengameart.org** — sprite packs, backgrounds
- **itch.io** — free game asset bundles

Replace the placeholder `Canvas`-drawn components in `lib/game/components/` with
real sprites loaded via `Flame.images.load(...)` once assets are ready.

---

## License

MIT
