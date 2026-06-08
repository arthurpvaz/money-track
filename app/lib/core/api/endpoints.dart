const String _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080',
);

class Endpoints {
  static String get base => _baseUrl;

  static String get login => '$_baseUrl/api/v1/auth/login';

  static String get accounts => '$_baseUrl/api/v1/accounts';
  static String account(int id) => '$_baseUrl/api/v1/accounts/$id';

  static String get categories => '$_baseUrl/api/v1/categories';
  static String category(int id) => '$_baseUrl/api/v1/categories/$id';

  static String get transactions => '$_baseUrl/api/v1/transactions';
  static String transaction(int id) => '$_baseUrl/api/v1/transactions/$id';

  static String get reportsMonthly => '$_baseUrl/api/v1/reports/monthly';
  static String get reportsByCategory => '$_baseUrl/api/v1/reports/by-category';
}
