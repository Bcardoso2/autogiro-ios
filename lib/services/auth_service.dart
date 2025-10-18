import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../config/api_config.dart';
import '../models/user.dart';
import '../config/api_client.dart';

class AuthService {
  final _dio = ApiClient().dio;

  User? _currentUser;
  User? get currentUser => _currentUser;

  // 🔥 NOVO: Gerenciamento de Token JWT
  static const String _tokenKey = 'auth_token';

  // 🔥 NOVO: Salvar token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    print('✅ Token JWT salvo');
  }

  // 🔥 NOVO: Pegar token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // 🔥 NOVO: Remover token
  Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    print('🗑️ Token JWT removido');
  }

  // 🔥 NOVO: Verificar se está autenticado
  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

// 🔥 MODIFICADO: Login com JWT
Future<bool> login(String phone, String password) async {
  try {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'phone': phone,
        'password': password,
      },
    );

    if (response.statusCode == 200 && response.data['success'] == true) {
      // 🔥 SALVAR TOKEN JWT
      final token = response.data['token'];
      if (token != null) {
        await _saveToken(token);
        
        // 🔥 ADICIONAR TOKEN AO HEADER DO DIO IMEDIATAMENTE
        _dio.options.headers['Authorization'] = 'Bearer $token';
        print('🔑 Token adicionado ao header do Dio');  // ← ESTA LINHA ESTÁ FALTANDO!
      }
      
      _currentUser = User.fromJson(response.data['user']);
      await _saveUser(_currentUser!);
      print('✅ Login bem-sucedido: ${_currentUser!.name}');
      
      // Enviar token FCM para o backend
      await _sendFCMTokenToBackend();
      
      return true;
    }
    
    print('❌ Login falhou: ${response.data}');
    return false;
  } catch (e) {
    print('❌ Erro no login: $e');
    return false;
  }
}
  // 🔥 MODIFICADO: Register com JWT
// 🔥 MODIFICADO: Register com JWT
Future<bool> register({
  required String name,
  required String phone,
  required String password,
  String? email,
}) async {
  try {
    final response = await _dio.post(
      '/auth/register',
      data: {
        'name': name,
        'phone': phone,
        'password': password,
        'email': email,
      },
    );

    if (response.statusCode == 200 && response.data['success'] == true) {
      // 🔥 SALVAR TOKEN JWT
      final token = response.data['token'];
      if (token != null) {
        await _saveToken(token);
        
        // 🔥 ADICIONAR TOKEN AO HEADER DO DIO IMEDIATAMENTE
        _dio.options.headers['Authorization'] = 'Bearer $token';
        print('🔑 Token adicionado ao header do Dio');  // ← ESTA LINHA ESTÁ FALTANDO!
      }
      
      _currentUser = User.fromJson(response.data['user']);
      await _saveUser(_currentUser!);
      print('✅ Registro bem-sucedido: ${_currentUser!.name}');
      
      // Enviar token FCM para o backend
      await _sendFCMTokenToBackend();
      
      return true;
    }
    return false;
  } catch (e) {
    print('❌ Erro no registro: $e');
    return false;
  }
}
  // 🔥 MODIFICADO: CheckAuth com JWT
  Future<bool> checkAuth() async {
    try {
      // 🔥 PEGAR TOKEN E ADICIONAR AO HEADER
      final token = await getToken();
      if (token == null) {
        print('⚠️ Sem token JWT');
        return false;
      }
      
      // Adicionar token ao header antes de fazer a requisição
      _dio.options.headers['Authorization'] = 'Bearer $token';
      
      final response = await _dio.get('/auth/me');
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        _currentUser = User.fromJson(response.data['user']);
        await _saveUser(_currentUser!);
        print('✅ Auth verificado: ${_currentUser!.name}');
        
        // Enviar token FCM para o backend
        await _sendFCMTokenToBackend();
        
        return true;
      }
      
      if (response.statusCode == 401) {
        print('⚠️ Token inválido, removendo...');
        await _removeToken();
        return false;
      }
      
      return false;
    } catch (e) {
      print('❌ Erro ao verificar auth: $e');
      // Se der erro de autenticação, remover token
      if (e.toString().contains('401')) {
        await _removeToken();
      }
      return false;
    }
  }

  // 🔥 MODIFICADO: Logout com JWT
  Future<void> logout() async {
    try {
      // Remover token do backend antes de fazer logout
      await _removeFCMTokenFromBackend();
      
      // Logout não precisa fazer requisição ao backend com JWT
      // (o token expira sozinho)
      
    } catch (e) {
      print('❌ Erro no logout: $e');
    } finally {
      // 🔥 REMOVER TOKEN JWT
      await _removeToken();
      
      _currentUser = null;
      await _clearUser();
      
      // Remover header de autorização
      _dio.options.headers.remove('Authorization');
      
      print('✅ Logout realizado');
    }
  }

  // Enviar token FCM para o backend
  Future<void> _sendFCMTokenToBackend() async {
    try {
      // Obter token FCM
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      
      if (fcmToken == null) {
        print('⚠️ Token FCM não disponível');
        return;
      }
      
      // Detectar plataforma
      String platform = Platform.isAndroid ? 'android' : 'ios';
      
      print('📤 Enviando token FCM para backend...');
      
      final response = await _dio.post(
        '/notifications/save-token',
        data: {
          'fcm_token': fcmToken,
          'platform': platform,
        },
      );
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        print('✅ Token FCM salvo no backend');
      } else {
        print('⚠️ Falha ao salvar token: ${response.data}');
      }
      
    } catch (e) {
      print('❌ Erro ao enviar token FCM: $e');
      // Não faz throw para não quebrar o fluxo de login
    }
  }

  // Remover token do backend
  Future<void> _removeFCMTokenFromBackend() async {
    try {
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      
      if (fcmToken == null) return;
      
      print('🗑️ Removendo token FCM do backend...');
      
      await _dio.delete(
        '/notifications/remove-token',
        data: {
          'fcm_token': fcmToken,
        },
      );
      
      print('✅ Token FCM removido do backend');
      
    } catch (e) {
      print('❌ Erro ao remover token FCM: $e');
    }
  }

  Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user.toJson()));
  }

  Future<void> _clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  Future<User?> loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    
    if (userJson != null) {
      try {
        _currentUser = User.fromJson(jsonDecode(userJson));
        
        // 🔥 ADICIONAR: Restaurar token JWT no header
        final token = await getToken();
        if (token != null) {
          _dio.options.headers['Authorization'] = 'Bearer $token';
          print('🔑 Token restaurado no header do Dio');
        }
        
        return _currentUser;
      } catch (e) {
        print('❌ Erro ao carregar usuário salvo: $e');
      }
    }
    return null;
  }

  Future<bool> acceptTerms() async {
    try {
      final response = await _dio.post('/auth/accept-terms');
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        _currentUser = User.fromJson(response.data['user']);
        await _saveUser(_currentUser!);
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Erro ao aceitar termos: $e');
      return false;
    }
  }
}