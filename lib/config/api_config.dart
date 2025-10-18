class ApiConfig {
  // Mude para o IP da sua máquina quando testar localmente
  // ou use a URL do Render em produção
  static const String baseUrl = 'https://autogiro.onrender.com/api';
  
  // Endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String logout = '$baseUrl/auth/logout';
  static const String me = '$baseUrl/auth/me';
  static const String vehicles = '$baseUrl/vehicles';
  static const String proposals = '$baseUrl/proposals';
  static const String credits = '$baseUrl/credits';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}