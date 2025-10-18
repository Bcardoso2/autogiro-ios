import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late final Dio dio;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    // Inicializa o Dio com configurações básicas
    dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectionTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ));
    
    // 🔥 ADICIONAR INTERCEPTOR JWT
    _addJWTInterceptor();
  }

  // 🔥 INTERCEPTOR JWT CORRIGIDO
  void _addJWTInterceptor() {
    dio.interceptors.add(
      QueuedInterceptorsWrapper( // 🔥 MUDOU: QueuedInterceptorsWrapper em vez de InterceptorsWrapper
        onRequest: (options, handler) async {
          // 🔥 PEGAR TOKEN E ADICIONAR AO HEADER
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            print('🔑 Token JWT adicionado ao header');
          } else {
            print('⚠️ Sem token JWT');
          }
          
          print('📤 Requisição: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('📥 Resposta: ${response.statusCode} ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (error, handler) async {
          print('❌ Erro: ${error.response?.statusCode} - ${error.message}');
          
          // 🔥 Se token inválido (401), remover token local
          if (error.response?.statusCode == 401) {
            print('⚠️ Token inválido, removendo...');
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove('auth_token');
          }
          
          return handler.next(error);
        },
      ),
    );
    
    print('✅ ApiClient inicializado com JWT');
  }
}