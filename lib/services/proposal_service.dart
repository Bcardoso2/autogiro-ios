import '../models/proposal.dart';
import '../models/vehicle.dart';
import '../config/api_client.dart';

class ProposalService {
  final _dio = ApiClient().dio;

  Future<bool> createProposal({
    required String vehicleExternalId,
    required double proposalAmount,
    required String customerName,
    required String customerPhone,
    String? customerEmail,
  }) async {
    try {
      final response = await _dio.post(
        '/proposals',
        data: {
          'vehicle_external_id': vehicleExternalId,
          'proposal_amount': proposalAmount,
          'customer_name': customerName,
          'customer_phone': customerPhone,
          'customer_email': customerEmail,
        },
      );

      return response.data['success'] == true;
    } catch (e) {
      print('❌ Erro ao criar proposta: $e');
      return false;
    }
  }

  Future<List<Proposal>> getMyProposals() async {
    try {
      print('🔍 Buscando propostas...');
      
      final response = await _dio.get('/proposals/my');
      
      print('📦 Status: ${response.statusCode}');
      print('📦 Success: ${response.data['success']}');
      
      if (response.data['success'] == true) {
        final List proposalsJson = response.data['proposals'] ?? [];
        
        print('✅ Total de propostas recebidas: ${proposalsJson.length}');
        
        if (proposalsJson.isEmpty) {
          print('⚠️ Nenhuma proposta encontrada');
          return [];
        }
        
        final proposals = proposalsJson.map((json) {
          try {
            return Proposal.fromJson(json);
          } catch (e, stack) {
            print('❌ Erro ao parsear proposta: $e');
            print('📄 JSON: $json');
            print('📍 Stack: $stack');
            rethrow;
          }
        }).toList();
        
        print('✅ ${proposals.length} propostas parseadas com sucesso');
        
        return proposals;
      }
      
      print('⚠️ Response success = false');
      print('📄 Response data: ${response.data}');
      return [];
    } catch (e, stack) {
      print('❌ Erro ao buscar propostas: $e');
      print('📍 Stack: $stack');
      return [];
    }
  }

  // NOVO: Buscar veículo específico por external_id
  Future<Vehicle?> getVehicleByExternalId(String externalId) async {
    try {
      print('🔍 Buscando veículo $externalId...');
      
      final response = await _dio.get('/vehicles');
      
      if (response.data['success'] == true) {
        final List vehiclesJson = response.data['vehicles'] ?? [];
        
        // Procurar o veículo pelo external_id
        final vehicleJson = vehiclesJson.firstWhere(
          (v) => v['external_id'] == externalId,
          orElse: () => null,
        );
        
        if (vehicleJson != null) {
          return Vehicle.fromJson(vehicleJson);
        }
      }
      
      print('⚠️ Veículo não encontrado');
      return null;
    } catch (e) {
      print('❌ Erro ao buscar veículo: $e');
      return null;
    }
  }

  // NOVO: Atualizar status da proposta (se necessário no futuro)
  Future<bool> updateProposalStatus({
    required String proposalId,
    required String status,
    double? finalAmount,
  }) async {
    try {
      final data = {
        'status': status,
        if (finalAmount != null) 'final_amount': finalAmount,
      };

      final response = await _dio.patch(
        '/proposals/$proposalId/status',
        data: data,
      );

      return response.data['success'] == true;
    } catch (e) {
      print('❌ Erro ao atualizar status: $e');
      return false;
    }
  }

  // NOVO: Buscar detalhes completos de uma proposta
  Future<Map<String, dynamic>?> getProposalDetails(String proposalId) async {
    try {
      final proposals = await getMyProposals();
      final proposal = proposals.firstWhere(
        (p) => p.id == proposalId,
        orElse: () => throw Exception('Proposta não encontrada'),
      );

      // Buscar também os dados do veículo
      final vehicle = await getVehicleByExternalId(proposal.vehicleExternalId);

      return {
        'proposal': proposal,
        'vehicle': vehicle,
      };
    } catch (e) {
      print('❌ Erro ao buscar detalhes: $e');
      return null;
    }
  }
}