import 'dart:convert';

class Proposal {
  final String id;
  final String vehicleExternalId;
  final String vehicleTitle;
  final double proposalAmount;
  final double? finalAmount;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final dynamic vehicleInfo; // ⭐ ADICIONE ESTA LINHA

  Proposal({
    required this.id,
    required this.vehicleExternalId,
    required this.vehicleTitle,
    required this.proposalAmount,
    this.finalAmount,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.vehicleInfo, // ⭐ ADICIONE ESTA LINHA
  });

  factory Proposal.fromJson(Map<String, dynamic> json) {
    print('🔧 Parseando proposta ID: ${json['id']}');
    print('📦 JSON completo: $json');
    
    // Construir o título do veículo
    String vehicleTitle = 'Veículo';
    
    try {
      // Tentar pegar do vehicle_title direto
      if (json['vehicle_title'] != null && json['vehicle_title'].toString().isNotEmpty) {
        vehicleTitle = json['vehicle_title'];
      } 
      // Se não tiver, tentar construir a partir de vehicle_info
      else if (json['vehicle_info'] != null) {
        var vehicleInfo = json['vehicle_info'];
        
        // Se vier como string JSON, fazer parse
        if (vehicleInfo is String && vehicleInfo.isNotEmpty) {
          try {
            vehicleInfo = jsonDecode(vehicleInfo);
          } catch (e) {
            print('⚠️ vehicle_info não é JSON válido: $vehicleInfo');
          }
        }
        
        // Extrair marca, modelo e ano
        if (vehicleInfo is Map) {
          final brand = vehicleInfo['brand'] ?? vehicleInfo['marca'] ?? '';
          final model = vehicleInfo['model'] ?? vehicleInfo['modelo'] ?? '';
          final year = vehicleInfo['year'] ?? vehicleInfo['ano'] ?? '';
          
          if (brand.isNotEmpty || model.isNotEmpty) {
            vehicleTitle = '$brand $model${year.toString().isNotEmpty ? " $year" : ""}'.trim();
          }
          
          print('✅ Título construído: $vehicleTitle');
        }
      }
      // Se não tiver vehicle_info, tentar pegar brand, model, year direto
      else {
        final brand = json['brand'] ?? json['marca'] ?? '';
        final model = json['model'] ?? json['modelo'] ?? '';
        final year = json['year'] ?? json['ano'] ?? '';
        
        if (brand.isNotEmpty || model.isNotEmpty) {
          vehicleTitle = '$brand $model${year.toString().isNotEmpty ? " $year" : ""}'.trim();
          print('✅ Título construído dos campos diretos: $vehicleTitle');
        }
      }
    } catch (e) {
      print('❌ Erro ao construir vehicle_title: $e');
      vehicleTitle = 'Veículo (${json['vehicle_external_id'] ?? 'ID desconhecido'})';
    }

    return Proposal(
      id: json['id']?.toString() ?? '',
      vehicleExternalId: json['vehicle_external_id']?.toString() ?? '',
      vehicleTitle: vehicleTitle,
      proposalAmount: _parseDouble(json['proposal_amount']),
      finalAmount: json['final_amount'] != null 
          ? _parseDouble(json['final_amount']) 
          : null,
      customerName: json['customer_name']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      customerEmail: json['customer_email']?.toString(),
      status: json['status']?.toString() ?? 'pending',
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: json['updated_at'] != null 
          ? _parseDateTime(json['updated_at']) 
          : null,
      vehicleInfo: json['vehicle_info'], // ⭐ ADICIONE ESTA LINHA
    );
  }

  // Helper para parsear double com segurança
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Helper para parsear DateTime com segurança
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        print('❌ Erro ao parsear data: $value');
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicle_external_id': vehicleExternalId,
      'vehicle_title': vehicleTitle,
      'proposal_amount': proposalAmount,
      'final_amount': finalAmount,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'vehicle_info': vehicleInfo, // ⭐ ADICIONE ESTA LINHA
    };
  }
}