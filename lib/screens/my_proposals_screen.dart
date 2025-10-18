import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/proposal.dart';
import '../models/vehicle.dart';
import '../services/proposal_service.dart';
import '../services/vehicle_service.dart';

const kPrimaryDark = Color(0xFF0f172a);
const kCardColor = Color(0xFF1e1b29);
const kBorderColor = Color(0xFF334155);
const kSuccessColor = Color(0xFF10b981);
const kTextLight = Color(0xFFcbd5e1);
const kTextMuted = Color(0xFF94a3b8);

class MyProposalsScreenContent extends StatefulWidget {
  const MyProposalsScreenContent({Key? key}) : super(key: key);

  @override
  State<MyProposalsScreenContent> createState() => _MyProposalsScreenContentState();
}

class _MyProposalsScreenContentState extends State<MyProposalsScreenContent> {
  final ProposalService _proposalService = ProposalService();
  final VehicleService _vehicleService = VehicleService();
  List<Proposal> _proposals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProposals();
  }

  Future<void> _loadProposals() async {
    setState(() => _isLoading = true);
    final proposals = await _proposalService.getMyProposals();
    setState(() {
      _proposals = proposals;
      _isLoading = false;
    });
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return formatter.format(price);
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  String _formatNumber(int number) {
    return NumberFormat('#,###', 'pt_BR').format(number);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
      case 'won':
      case 'bank_approved':
      case 'completed':
        return const Color(0xFF10b981);
      case 'rejected':
      case 'bank_rejected':
        return const Color(0xFFef4444);
      case 'outbid':
        return const Color(0xFF06b6d4);
      case 'awaiting_bank':
      case 'pending':
        return const Color(0xFFf59e0b);
      case 'in_withdrawal':
        return const Color(0xFF3b82f6);
      default:
        return const Color(0xFF94a3b8);
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return '⏳ Pendente';
      case 'accepted':
        return '✓ Aceita';
      case 'rejected':
        return '✗ Rejeitada';
      case 'outbid':
        return '↗ Superada';
      case 'won':
        return '🎉 Arrematada!';
      case 'awaiting_bank':
        return '🏦 Aguard. Banco';
      case 'bank_approved':
        return '✓ Banco Aprovou';
      case 'bank_rejected':
        return '✗ Banco Recusou';
      case 'in_withdrawal':
        return '🚗 Em Retirada';
      case 'completed':
        return '🎊 Concluído';
      default:
        return status;
    }
  }

  int _getStatusStep(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 0;
      case 'accepted':
        return 1;
      case 'won':
        return 2;
      case 'awaiting_bank':
      case 'bank_approved':
        return 3;
      case 'in_withdrawal':
        return 4;
      case 'completed':
        return 5;
      default:
        return -1;
    }
  }

  Future<void> _showVehicleDetails(Proposal proposal) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF3b82f6)),
      ),
    );

    try {
      final vehicle = await _vehicleService.getVehicleByExternalId(
        proposal.vehicleExternalId
      );
      
      if (!mounted) return;
      Navigator.pop(context);
      
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => _buildVehicleDetailsModal(
          vehicle ?? _createVehicleFromProposal(proposal)
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => _buildVehicleDetailsModal(
          _createVehicleFromProposal(proposal)
        ),
      );
    }
  }

  Future<void> _showVehicleGallery(Proposal proposal) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF3b82f6)),
      ),
    );

    try {
      final vehicle = await _vehicleService.getVehicleByExternalId(
        proposal.vehicleExternalId
      );
      
      if (!mounted) return;
      Navigator.pop(context);
      
      final List<String> imageUrls = vehicle?.images.map((img) => img.url).toList() ?? [];
      
      if (imageUrls.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nenhuma imagem disponível para este veículo'),
            backgroundColor: Color(0xFFef4444),
          ),
        );
        return;
      }
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => _VehicleGalleryScreen(
            images: imageUrls,
            title: proposal.vehicleTitle,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao carregar fotos do veículo'),
          backgroundColor: Color(0xFFef4444),
        ),
      );
    }
  }

  Vehicle _createVehicleFromProposal(Proposal proposal) {
    Map<String, dynamic> vehicleInfo = {};
    
    if (proposal.vehicleInfo != null) {
      try {
        if (proposal.vehicleInfo is String) {
          vehicleInfo = jsonDecode(proposal.vehicleInfo as String) as Map<String, dynamic>;
        } else if (proposal.vehicleInfo is Map) {
          vehicleInfo = Map<String, dynamic>.from(proposal.vehicleInfo as Map);
        }
      } catch (e) {
        print('Erro ao fazer parse do vehicle_info: $e');
      }
    }

    return Vehicle.fromJson({
      'id': proposal.vehicleExternalId,
      'external_id': proposal.vehicleExternalId,
      'title': proposal.vehicleTitle,
      'brand': vehicleInfo['brand'] ?? 'N/A',
      'model': vehicleInfo['model'] ?? 'N/A',
      'year': vehicleInfo['year'] ?? 0,
      'price': proposal.proposalAmount,
      'mileage': vehicleInfo['mileage'] ?? 0,
      'fuel_type': vehicleInfo['fuel_type'] ?? vehicleInfo['fuel_name'],
      'transmission': vehicleInfo['transmission'] ?? vehicleInfo['drive_shift_name'],
      'color': vehicleInfo['color'] ?? vehicleInfo['color_name'],
      'description': vehicleInfo['description'],
      'location': vehicleInfo['location'],
      'images': vehicleInfo['images'] ?? vehicleInfo['image_gallery'] ?? [],
      'laudo_file_url': vehicleInfo['laudo_file_url'] ?? vehicleInfo['precautionary_report']?['file_url'],
    });
  }

  Widget _buildVehicleDetailsModal(Vehicle vehicle) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: kCardColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kTextMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        vehicle.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(color: kBorderColor, height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildDetailCard('Informações do Veículo', [
                      _buildDetailRow('Marca/Modelo', '${vehicle.brand} ${vehicle.model}'),
                      _buildDetailRow('Ano', '${vehicle.year}'),
                      _buildDetailRow('Quilometragem', '${_formatNumber(vehicle.mileage)} km'),
                      _buildDetailRow('Combustível', vehicle.fuelType ?? 'N/A'),
                      _buildDetailRow('Transmissão', vehicle.transmission ?? 'N/A'),
                      _buildDetailRow('Cor', vehicle.color ?? 'N/A'),
                      _buildDetailRow('Preço', _formatPrice(vehicle.price)),
                      _buildDetailRow('Localização', vehicle.location ?? 'N/A'),
                    ]),
                    if (vehicle.description != null && vehicle.description!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildDetailCard('Descrição', [
                        Text(
                          vehicle.description!,
                          style: const TextStyle(
                            color: kTextLight,
                            height: 1.5,
                          ),
                        ),
                      ]),
                    ],
                    if (vehicle.laudoFileUrl != null && vehicle.laudoFileUrl!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Laudo: ${vehicle.laudoFileUrl}')),
                          );
                        },
                        icon: const Icon(Icons.description),
                        label: const Text('Ver Laudo Completo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFf59e0b),
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kPrimaryDark.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF3b82f6),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: kTextMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kPrimaryDark,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              backgroundColor: kCardColor,
              color: kSuccessColor,
              onRefresh: _loadProposals,
              child: _proposals.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[500]),
                          const SizedBox(height: 16),
                          Text(
                            'Você ainda não fez nenhuma proposta',
                            style: TextStyle(color: Colors.grey[400], fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _proposals.length,
                      itemBuilder: (context, index) {
                        return _buildProposalCard(_proposals[index]);
                      },
                    ),
            ),
    );
  }

  Widget _buildProposalCard(Proposal proposal) {
    final currentStep = _getStatusStep(proposal.status);
    final isFailed = currentStep == -1;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorderColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  proposal.vehicleTitle,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getStatusColor(proposal.status).withOpacity(0.15),
                  border: Border.all(color: _getStatusColor(proposal.status), width: 1.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusText(proposal.status),
                  style: TextStyle(
                    color: _getStatusColor(proposal.status),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kSuccessColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text('Valor Proposto', style: TextStyle(color: kTextMuted, fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        _formatPrice(proposal.proposalAmount),
                        style: const TextStyle(color: kSuccessColor, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              if (proposal.finalAmount != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kSuccessColor.withOpacity(0.2),
                      border: Border.all(color: kSuccessColor.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text('🏆 Arrematado', style: TextStyle(color: kTextMuted, fontSize: 11)),
                        const SizedBox(height: 4),
                        Text(
                          _formatPrice(proposal.finalAmount!),
                          style: const TextStyle(color: kSuccessColor, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          if (!isFailed) _buildTimeline(currentStep),
          const SizedBox(height: 16),
          if (proposal.customerEmail != null) _buildInfoRow('Email', proposal.customerEmail!),
          const Divider(color: kBorderColor, height: 24),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: kTextMuted),
              const SizedBox(width: 4),
              Text(
                _formatDate(proposal.createdAt),
                style: const TextStyle(color: kTextMuted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showVehicleDetails(proposal),
                  icon: const Icon(Icons.info_outline, size: 18),
                  label: const Text('Detalhes', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563eb),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showVehicleGallery(proposal),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Fotos', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8b5cf6),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(int currentStep) {
    final steps = [
      {'icon': '📝', 'label': 'Enviada'},
      {'icon': '✓', 'label': 'Aceita'},
      {'icon': '🏆', 'label': 'Arrematada'},
      {'icon': '🏦', 'label': 'Banco'},
      {'icon': '🚗', 'label': 'Retirada'},
      {'icon': '✓', 'label': 'Concluído'},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kPrimaryDark.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROGRESSO DA PROPOSTA',
            style: TextStyle(color: kTextMuted, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(steps.length, (index) {
              final isCompleted = index < currentStep;
              final isCurrent = index == currentStep;

              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isCompleted || isCurrent ? kSuccessColor : Colors.transparent,
                              border: Border.all(
                                color: isCompleted || isCurrent ? kSuccessColor : kTextMuted,
                                width: 2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(steps[index]['icon'] as String, style: const TextStyle(fontSize: 14)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            steps[index]['label'] as String,
                            style: TextStyle(
                              color: isCurrent ? Colors.white : kTextMuted,
                              fontSize: 9,
                              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    if (index < steps.length - 1)
                      Container(width: 12, height: 2, color: isCompleted ? kSuccessColor : kTextMuted),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text('$label:', style: const TextStyle(color: kTextMuted, fontSize: 14)),
          ),
          Expanded(child: Text(value, style: const TextStyle(color: kTextLight, fontSize: 14))),
        ],
      ),
    );
  }
}

class _VehicleGalleryScreen extends StatefulWidget {
  final List<String> images;
  final String title;

  const _VehicleGalleryScreen({
    required this.images,
    required this.title,
  });

  @override
  State<_VehicleGalleryScreen> createState() => _VehicleGalleryScreenState();
}

class _VehicleGalleryScreenState extends State<_VehicleGalleryScreen> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(widget.title),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  child: Center(
                    child: Image.network(
                      widget.images[index],
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF3b82f6),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error, color: Colors.white, size: 64),
                              SizedBox(height: 16),
                              Text(
                                'Erro ao carregar imagem',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Foto ${_currentPage + 1} de ${widget.images.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MyProposalsScreen extends StatelessWidget {
  const MyProposalsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryDark,
      appBar: AppBar(
        backgroundColor: kCardColor,
        elevation: 0,
        title: const Text('Minhas Propostas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const MyProposalsScreenContent(),
    );
  }
}