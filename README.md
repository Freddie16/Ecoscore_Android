# EcoScore.AI — Flutter Android App

ESG compliance mobile app for Kenyan SMEs, connecting to the EcoScore.AI backend.

## Prerequisites
- Flutter 3.x SDK → https://flutter.dev/docs/get-started/install
- Android Studio or VS Code with Flutter extension
- Android SDK (API 21+)

## Setup

```bash
# 1. Clone / create the project
flutter create --org com.ecoscore ecoscore_ai
# Replace the generated lib/ folder with the files provided

# 2. Install dependencies
flutter pub get

# 3. Run on Android device/emulator
flutter run
```

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── core/
│   ├── api/
│   │   ├── api_client.dart            # Dio HTTP client + JWT interceptor
│   │   └── api_provider.dart          # Riverpod provider for ApiClient
│   ├── constants/
│   │   ├── app_constants.dart         # Base URL, storage keys, enums
│   │   └── app_routes.dart            # go_router configuration
│   └── theme/
│       └── app_theme.dart             # Dark theme, colors, typography
│
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── models/user_model.dart
│   │   │   └── repositories/auth_repository.dart
│   │   └── presentation/
│   │       ├── providers/auth_provider.dart    # AsyncNotifier, login/register/logout
│   │       ├── screens/login_screen.dart
│   │       ├── screens/register_screen.dart
│   │       └── widgets/auth_text_field.dart, ecoscore_logo.dart
│   │
│   ├── dashboard/
│   │   ├── data/models/dashboard_model.dart
│   │   ├── data/repositories/dashboard_repository.dart
│   │   └── presentation/
│   │       ├── providers/dashboard_provider.dart
│   │       └── screens/dashboard_screen.dart    # KPI cards, emission chart, ledger
│   │
│   ├── analysis/
│   │   ├── data/models/esg_report_model.dart
│   │   ├── data/repositories/analysis_repository.dart
│   │   └── presentation/
│   │       ├── providers/analysis_provider.dart  # AuditNotifier state machine
│   │       └── screens/analysis_screen.dart      # CSV upload + AI audit results
│   │
│   ├── suppliers/
│   │   ├── data/models/supplier_model.dart
│   │   ├── data/repositories/suppliers_repository.dart
│   │   └── presentation/
│   │       ├── providers/suppliers_provider.dart
│   │       ├── screens/suppliers_screen.dart      # List + add sheet
│   │       └── screens/supplier_detail_screen.dart # Detail + AI risk assessment
│   │
│   ├── carbon/
│   │   ├── data/models/carbon_model.dart
│   │   ├── data/repositories/carbon_repository.dart
│   │   └── presentation/
│   │       ├── providers/carbon_provider.dart
│   │       └── screens/carbon_screen.dart   # Register → Verify → List → Sell
│   │
│   ├── marketplace/
│   │   ├── data/models/marketplace_model.dart
│   │   ├── data/repositories/marketplace_repository.dart
│   │   └── presentation/
│   │       ├── providers/marketplace_provider.dart
│   │       └── screens/marketplace_screen.dart   # Green funds + applications
│   │
│   └── advisor/
│       └── presentation/screens/advisor_screen.dart   # AI chat UI
│
└── shared/
    └── widgets/
        ├── main_shell.dart        # Bottom navigation shell
        ├── stat_card.dart         # KPI card widget
        ├── section_header.dart    # Section title widget
        └── eco_score_ring.dart    # Animated score ring

android/
└── app/src/main/AndroidManifest.xml  # INTERNET permission
```

## Backend API
Base URL: `https://ecoscore-backend.onrender.com/api`

### Endpoints used:
| Feature | Method | Endpoint |
|---------|--------|----------|
| Register | POST | /auth/register |
| Login | POST | /auth/login |
| Get user | GET | /auth/me |
| Dashboard | GET | /dashboard/stats |
| Run audit | POST | /analysis/audit |
| Get reports | GET | /analysis/reports |
| AI chat | POST | /analysis/chat |
| Get suppliers | GET | /suppliers |
| Add supplier | POST | /suppliers |
| Supplier detail | GET | /suppliers/:id |
| AI risk assess | POST | /suppliers/:id/assess |
| Carbon credits | GET | /carbon |
| Create credit | POST | /carbon |
| Verify credit | PATCH | /carbon/:id/verify |
| List credit | PATCH | /carbon/:id/list |
| Sell credit | PATCH | /carbon/:id/sell |
| Green funds | GET | /marketplace/funds |
| Apply to fund | POST | /marketplace/apply/:id |
| Applications | GET | /marketplace/applications |

## State Management
Uses **Riverpod 2.x**:
- `FutureProvider` → data fetching (dashboard, suppliers, funds)
- `AsyncNotifierProvider` → auth state machine
- `StateNotifierProvider` → audit state machine
- `Provider` → repositories and API client

## Key dependencies
```yaml
flutter_riverpod: ^2.5.1   # State management
dio: ^5.4.3                 # HTTP client
go_router: ^14.2.0          # Navigation
flutter_secure_storage: ^9.2.2  # JWT storage
fl_chart: ^0.68.0           # Charts
file_picker: ^8.0.3         # CSV upload
```
