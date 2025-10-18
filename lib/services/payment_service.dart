import '../config/api_client.dart';

class PaymentService {
  final _dio = ApiClient().dio;

  Future<Map<String, dynamic>?> requestRecharge(int amount) async {
    try {
      final response = await _dio.post(
        '/credits/request-recharge',
        data: {'amount': amount},
      );

      if (response.data['success'] == true) {
        return response.data['purchase'];
      }
      return null;
    } catch (e) {
      print('Erro ao solicitar recarga: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> checkPayment(String purchaseId) async {
    try {
      final response = await _dio.get('/credits/check-payment/$purchaseId');

      if (response.data['success'] == true) {
        return response.data;
      }
      return null;
    } catch (e) {
      print('Erro ao verificar pagamento: $e');
      return null;
    }
  }
}