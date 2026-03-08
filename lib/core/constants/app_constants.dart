class AppConstants {
  AppConstants._();

  // ── API ──────────────────────────────────────────────────────────────────
  static const String baseUrl = 'https://ecoscore-backend.onrender.com/api';
  static const int connectTimeout = 30000; // ms
  static const int receiveTimeout = 60000; // ms — AI calls can be slow

  // ── Storage keys ─────────────────────────────────────────────────────────
  static const String tokenKey = 'eco_token';
  static const String userKey = 'eco_user';

  // ── App info ─────────────────────────────────────────────────────────────
  static const String appName = 'EcoScore.AI';
  static const String appVersion = '1.0.0';

  // ── ESG score thresholds ─────────────────────────────────────────────────
  static const int scoreCritical = 40;   // 0–39: red
  static const int scoreWarning = 60;    // 40–59: orange
  static const int scoreGood = 80;       // 60–79: yellow-green
  // 80–100: green

  // ── Supplier categories ──────────────────────────────────────────────────
  static const List<String> supplierCategories = [
    'Logistics',
    'Manufacturing',
    'Raw Materials',
    'Services',
    'Energy',
    'Other',
  ];

  // ── Risk levels ──────────────────────────────────────────────────────────
  static const List<String> riskLevels = ['Low', 'Medium', 'High'];

  // ── Carbon standards ─────────────────────────────────────────────────────
  static const List<String> carbonStandards = [
    'Gold Standard',
    'Verra',
    'EcoScore-V',
    'Plan Vivo',
    'Climate Action Reserve',
  ];

  // ── Subscription tiers ───────────────────────────────────────────────────
  static const List<String> tiers = ['Free', 'Pro', 'Enterprise'];
}
