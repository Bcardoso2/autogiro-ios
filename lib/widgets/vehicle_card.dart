import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/vehicle.dart';

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onTap;

  const VehicleCard({
    Key? key,
    required this.vehicle,
    required this.onTap,
  }) : super(key: key);

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return formatter.format(price);
  }

  String _formatNumber(int number) {
    final formatter = NumberFormat('#,###', 'pt_BR');
    return formatter.format(number);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF001C49).withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF001C49).withOpacity(0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagem
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: vehicle.images.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: vehicle.images[0].url,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 200,
                        color: const Color(0xFFe2e8f0),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Color(0xFF001C49)),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 200,
                        color: const Color(0xFFe2e8f0),
                        child: const Icon(Icons.image_not_supported, color: Color(0xFF94a3b8)),
                      ),
                    )
                  : Container(
                      height: 200,
                      color: const Color(0xFFe2e8f0),
                      child: const Center(
                        child: Icon(Icons.directions_car, size: 48, color: Color(0xFF94a3b8)),
                      ),
                    ),
            ),

            // Conteúdo
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título e Categoria
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${vehicle.brand} ${vehicle.model}',
                          style: const TextStyle(
                            color: Color(0xFF1e293b),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (vehicle.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8b5cf6).withOpacity(0.1),
                            border: Border.all(color: const Color(0xFF8b5cf6).withOpacity(0.2)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            vehicle.category!,
                            style: const TextStyle(
                              color: Color(0xFF8b5cf6),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Localização
                  if (vehicle.location != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, size: 18, color: Color(0xFF64748b)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              vehicle.location!,
                              style: const TextStyle(
                                color: Color(0xFF64748b),
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Ano
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 18, color: Color(0xFF64748b)),
                        const SizedBox(width: 8),
                        Text(
                          'Ano: ${vehicle.year}',
                          style: const TextStyle(
                            color: Color(0xFF1e293b),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Quilometragem
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.speed, size: 18, color: Color(0xFF64748b)),
                        const SizedBox(width: 8),
                        Text(
                          '${_formatNumber(vehicle.mileage)} km',
                          style: const TextStyle(
                            color: Color(0xFF1e293b),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Combustível
                  if (vehicle.fuelType != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.local_gas_station, size: 18, color: Color(0xFF64748b)),
                          const SizedBox(width: 8),
                          Text(
                            vehicle.fuelType!,
                            style: const TextStyle(
                              color: Color(0xFF1e293b),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Transmissão
                  if (vehicle.transmission != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.settings, size: 18, color: Color(0xFF64748b)),
                          const SizedBox(width: 8),
                          Text(
                            vehicle.transmission!,
                            style: const TextStyle(
                              color: Color(0xFF1e293b),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Preço
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10b981).withOpacity(0.1),
                      border: Border.all(color: const Color(0xFF10b981).withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _formatPrice(vehicle.price),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF10b981),
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}