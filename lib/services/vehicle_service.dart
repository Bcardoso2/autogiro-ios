import '../models/vehicle.dart';
import '../config/api_client.dart';

class VehicleService {
  final _dio = ApiClient().dio;

  Future<List<Vehicle>> getVehicles() async {
    try {
      final response = await _dio.get('/vehicles');
      
      if (response.data['success'] == true) {
        final List vehiclesJson = response.data['vehicles'];
        return vehiclesJson.map((json) => Vehicle.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Erro ao buscar veículos: $e');
      return [];
    }
  }

  Future<Vehicle?> getVehicleById(String id) async {
    try {
      final response = await _dio.get('/vehicles/$id');
      
      if (response.data['success'] == true) {
        return Vehicle.fromJson(response.data['vehicle']);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar veículo: $e');
      return null;
    }
  }

  /// ⭐ NOVO MÉTODO: Busca veículo por external_id (INCLUI INATIVOS)
  /// Este método é crucial para buscar veículos de propostas antigas
  Future<Vehicle?> getVehicleByExternalId(String externalId) async {
    try {
      final response = await _dio.get('/vehicles/by-external-id/$externalId');
      
      if (response.data['success'] == true) {
        return Vehicle.fromJson(response.data['vehicle']);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar veículo por external_id: $e');
      return null;
    }
  }

  /// ⭐ MÉTODO ALTERNATIVO: Se você preferir retornar Map ao invés de Vehicle
  /// Útil quando não quer converter para o modelo completo
  Future<Map<String, dynamic>?> getVehicleDataByExternalId(String externalId) async {
    try {
      final response = await _dio.get('/vehicles/by-external-id/$externalId');
      
      if (response.data['success'] == true) {
        return response.data['vehicle'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Erro ao buscar dados do veículo: $e');
      return null;
    }
  }
}