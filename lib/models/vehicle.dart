import 'dart:convert';

class Vehicle {
  final String id;
  final String externalId;
  final String title;
  final String brand;
  final String model;
  final int year;
  final double price;
  final int mileage;
  final String? fuelType;
  final String? transmission;
  final String? color;
  final String? description;
  final String? category;
  final String? eventDate;
  final String? location;
  final List<VehicleImage> images;
  final String? laudoStatus;
  final String? laudoFileUrl;

  Vehicle({
    required this.id,
    required this.externalId,
    required this.title,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    required this.mileage,
    this.fuelType,
    this.transmission,
    this.color,
    this.description,
    this.category,
    this.eventDate,
    this.location,
    required this.images,
    this.laudoStatus,
    this.laudoFileUrl,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    // Parse seguro de imagens
    List<VehicleImage> imagesList = [];
    if (json['images'] != null) {
      try {
        final images = json['images'] is String 
            ? jsonDecode(json['images']) 
            : json['images'];
        
        if (images is List) {
          imagesList = images
              .map((img) => VehicleImage.fromJson(img))
              .toList();
        }
      } catch (e) {
        print('Erro ao parsear imagens: $e');
      }
    }

    // Parse seguro do preço
    double parsePrice(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0;
    }

    // Parse seguro do ano
    int parseYear(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      if (value is double) return value.toInt();
      return 0;
    }

    // Parse seguro da quilometragem
    int parseMileage(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) {
        return int.tryParse(value) ?? 0;
      }
      if (value is double) return value.toInt();
      return 0;
    }

    return Vehicle(
      id: json['id'] ?? '',
      externalId: json['external_id'] ?? '',
      title: json['title'] ?? 'Veículo sem título',
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      year: parseYear(json['year']),
      price: parsePrice(json['price']),
      mileage: parseMileage(json['mileage']),
      fuelType: json['fuel_type'],
      transmission: json['transmission'],
      color: json['color'],
      description: json['description'],
      category: json['category'],
      eventDate: json['event_date'],
      location: json['location'],
      images: imagesList,
      laudoStatus: json['laudo_status'],
      laudoFileUrl: json['laudo_file_url'],
    );
  }
}

class VehicleImage {
  final String url;
  final String? thumb;
  final int? order;

  VehicleImage({
    required this.url,
    this.thumb,
    this.order,
  });

  factory VehicleImage.fromJson(Map<String, dynamic> json) {
    return VehicleImage(
      url: json['url'] ?? '',
      thumb: json['thumb'],
      order: json['order'],
    );
  }
}