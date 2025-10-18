import 'package:autogiro_app/screens/proposal_screen.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/vehicle.dart';

class VehicleDetailScreen extends StatefulWidget {
  final Vehicle vehicle;

  const VehicleDetailScreen({Key? key, required this.vehicle}) : super(key: key);

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  int _currentImageIndex = 0;
  bool _isLoadingLaudo = false;

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return formatter.format(price);
  }

  String _formatNumber(int number) {
    final formatter = NumberFormat('#,###', 'pt_BR');
    return formatter.format(number);
  }

  Future<void> _openLaudo() async {
    if (widget.vehicle.laudoFileUrl == null) return;

    setState(() => _isLoadingLaudo = true);

    try {
      final url = Uri.parse(widget.vehicle.laudoFileUrl!);
      
      // Tenta abrir no navegador externo
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched) {
        // Se falhar, tenta modo platform default
        final launchedDefault = await launchUrl(url);
        
        if (!launchedDefault && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível abrir o laudo. Verifique se você tem um visualizador de PDF instalado.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Abrindo laudo...'),
            backgroundColor: Color(0xFF10b981),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Erro ao abrir laudo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao abrir laudo. Instale um visualizador de PDF.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLaudo = false);
      }
    }
  }

  Future<void> _shareVehicle() async {
    // TODO: Implementar compartilhamento
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Funcionalidade de compartilhamento em breve'),
        backgroundColor: Color(0xFF3b82f6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f172a),
      body: CustomScrollView(
        slivers: [
          // App Bar com imagem
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFF1e293b),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: _shareVehicle,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: widget.vehicle.images.isNotEmpty
                  ? Stack(
                      children: [
                        PageView.builder(
                          itemCount: widget.vehicle.images.length,
                          onPageChanged: (index) {
                            setState(() => _currentImageIndex = index);
                          },
                          itemBuilder: (context, index) {
                            return CachedNetworkImage(
                              imageUrl: widget.vehicle.images[index].url,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: const Color(0xFF334155),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF3b82f6),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: const Color(0xFF334155),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.error_outline, 
                                      size: 48, 
                                      color: Color(0xFF64748b)
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Erro ao carregar imagem',
                                      style: TextStyle(color: Color(0xFF64748b)),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        if (widget.vehicle.images.length > 1)
                          Positioned(
                            bottom: 16,
                            right: 16,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_currentImageIndex + 1}/${widget.vehicle.images.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    )
                  : Container(
                      color: const Color(0xFF334155),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.directions_car, 
                            size: 64, 
                            color: Color(0xFF64748b)
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Sem imagens disponíveis',
                            style: TextStyle(color: Color(0xFF64748b)),
                          ),
                        ],
                      ),
                    ),
            ),
          ),

          // Conteúdo
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título e categoria
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${widget.vehicle.brand} ${widget.vehicle.model}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (widget.vehicle.category != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8b5cf6).withOpacity(0.1),
                            border: Border.all(color: const Color(0xFF8b5cf6).withOpacity(0.2)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.vehicle.category!,
                            style: const TextStyle(
                              color: Color(0xFF8b5cf6),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Preço
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10b981).withOpacity(0.05),
                      border: Border.all(color: const Color(0xFF10b981).withOpacity(0.1)),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Preço Anunciado',
                          style: TextStyle(
                            color: Color(0xFFcbd5e1),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatPrice(widget.vehicle.price),
                          style: const TextStyle(
                            color: Color(0xFF10b981),
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Status do Laudo
                  if (widget.vehicle.laudoFileUrl != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFf59e0b).withOpacity(0.1),
                        border: Border.all(color: const Color(0xFFf59e0b).withOpacity(0.2)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFf59e0b).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.verified,
                              color: Color(0xFFf59e0b),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Veículo com laudo disponível',
                              style: TextStyle(
                                color: Color(0xFFf59e0b),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (widget.vehicle.laudoFileUrl != null)
                    const SizedBox(height: 24),

                  // Informações
                  _buildInfoSection('Informações do Veículo', [
                    _buildInfoRow('Ano', '${widget.vehicle.year}'),
                    _buildInfoRow('Quilometragem', '${_formatNumber(widget.vehicle.mileage)} km'),
                    if (widget.vehicle.fuelType != null)
                      _buildInfoRow('Combustível', widget.vehicle.fuelType!),
                    if (widget.vehicle.transmission != null)
                      _buildInfoRow('Transmissão', widget.vehicle.transmission!),
                    if (widget.vehicle.color != null)
                      _buildInfoRow('Cor', widget.vehicle.color!),
                    if (widget.vehicle.location != null)
                      _buildInfoRow('Localização', widget.vehicle.location!),
                  ]),

                  // Descrição
                  if (widget.vehicle.description != null && widget.vehicle.description!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildInfoSection('Descrição', [
                      Text(
                        widget.vehicle.description!,
                        style: const TextStyle(
                          color: Color(0xFFcbd5e1),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ]),
                  ],

                  const SizedBox(height: 24),

                  // Botões de ação
                  Row(
                    children: [
                      if (widget.vehicle.laudoFileUrl != null)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoadingLaudo ? null : _openLaudo,
                            icon: _isLoadingLaudo
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.description),
                            label: Text(_isLoadingLaudo ? 'Abrindo...' : 'Ver Laudo'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFf59e0b),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      if (widget.vehicle.laudoFileUrl != null) const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProposalScreen(vehicle: widget.vehicle),
                              ),
                            );
                          },
                          icon: const Icon(Icons.assignment_turned_in),
                          label: const Text('Fazer Proposta'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10b981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b).withOpacity(0.5),
        border: Border.all(color: const Color(0xFF334155).withOpacity(0.1)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF3b82f6),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}