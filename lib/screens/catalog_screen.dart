import 'package:flutter/material.dart';
import '../services/vehicle_service.dart';
import '../models/vehicle.dart';
import '../widgets/vehicle_card.dart';
import 'vehicle_detail_screen.dart';

class CatalogScreenContent extends StatefulWidget {
  const CatalogScreenContent({Key? key}) : super(key: key);

  @override
  State<CatalogScreenContent> createState() => _CatalogScreenContentState();
}

class _CatalogScreenContentState extends State<CatalogScreenContent> {
  final VehicleService _vehicleService = VehicleService();
  final ScrollController _scrollController = ScrollController();
  
  List<Vehicle> _allVehicles = [];
  List<Vehicle> _filteredVehicles = [];
  List<Vehicle> _displayedVehicles = [];
  
  bool _isLoading = true;
  bool _isLoadingMore = false;
  
  String _selectedCategory = 'all';
  String _selectedEvent = 'all';
  final TextEditingController _searchController = TextEditingController();

  static const int _itemsPerPage = 60;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500) {
      _loadMoreVehicles();
    }
  }

Future<void> _loadVehicles() async {
  print('🔵 Iniciando carregamento de veículos...');
  setState(() => _isLoading = true);
  
  try {
    final vehicles = await _vehicleService.getVehicles();
    print('✅ Veículos carregados: ${vehicles.length}');
    
    setState(() {
      _allVehicles = vehicles;
      _filteredVehicles = vehicles;
      _currentPage = 0;
      _displayedVehicles = _getPageItems(0);
      _isLoading = false;
    });
  } catch (e) {
    print('❌ Erro ao carregar veículos: $e');
    setState(() => _isLoading = false);
  }
}
  Future<void> _loadMoreVehicles() async {
    if (_isLoadingMore || _displayedVehicles.length >= _filteredVehicles.length) {
      return;
    }

    setState(() => _isLoadingMore = true);

    setState(() {
      _currentPage++;
      _displayedVehicles.addAll(_getPageItems(_currentPage));
      _isLoadingMore = false;
    });
  }

  List<Vehicle> _getPageItems(int page) {
    final startIndex = page * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, _filteredVehicles.length);
    
    if (startIndex >= _filteredVehicles.length) {
      return [];
    }
    
    return _filteredVehicles.sublist(startIndex, endIndex);
  }

  void _applyFilters() {
    setState(() {
      _filteredVehicles = _allVehicles.where((vehicle) {
        final matchCategory = _selectedCategory == 'all' || vehicle.category == _selectedCategory;
        final matchEvent = _selectedEvent == 'all' || vehicle.eventDate == _selectedEvent;
        final matchSearch = _searchController.text.isEmpty ||
            vehicle.title.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            vehicle.brand.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            vehicle.model.toLowerCase().contains(_searchController.text.toLowerCase());
        
        return matchCategory && matchEvent && matchSearch;
      }).toList();

      _currentPage = 0;
      _displayedVehicles = _getPageItems(0);
    });
  }

  Map<String, List<Vehicle>> _groupByEventDate() {
    final Map<String, List<Vehicle>> grouped = {};
    
    for (var vehicle in _displayedVehicles) {
      final eventDate = vehicle.eventDate ?? 'sem-data';
      if (!grouped.containsKey(eventDate)) {
        grouped[eventDate] = [];
      }
      grouped[eventDate]!.add(vehicle);
    }
    
    return grouped;
  }

  String _formatEventDate(String eventDate) {
    if (eventDate == 'sem-data') return 'Sem data definida';
    
    try {
      final parts = eventDate.split('T')[0].split('-');
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    } catch (e) {
      return eventDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF001C49)))
        : RefreshIndicator(
            color: const Color(0xFF001C49),
            onRefresh: _loadVehicles,
            child: Column(
              children: [
                _buildFilters(),
                _buildResultsInfo(),
                Expanded(
                  child: _buildVehiclesList(),
                ),
              ],
            ),
          );
  }

  Widget _buildResultsInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFFf8fafc),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Mostrando ${_displayedVehicles.length} de ${_filteredVehicles.length} veículos',
            style: const TextStyle(
              color: Color(0xFF64748b),
              fontSize: 12,
            ),
          ),
          if (_filteredVehicles.length != _allVehicles.length)
            Text(
              '(${_allVehicles.length} no total)',
              style: const TextStyle(
                color: Color(0xFF94a3b8),
                fontSize: 11,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final uniqueEvents = _allVehicles
        .map((v) => v.eventDate)
        .where((e) => e != null)
        .toSet()
        .toList()
      ..sort((a, b) => b!.compareTo(a!));

    return Container(
      color: const Color(0xFFf8fafc),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Color(0xFF1e293b)),
            decoration: InputDecoration(
              hintText: 'Buscar por marca, modelo...',
              hintStyle: const TextStyle(color: Color(0xFF94a3b8)),
              prefixIcon: const Icon(Icons.search, color: Color(0xFF64748b)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFe2e8f0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFe2e8f0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF001C49), width: 2),
              ),
            ),
            onChanged: (_) => _applyFilters(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Color(0xFF1e293b), fontSize: 13),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFe2e8f0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFe2e8f0)),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Todas')),
                    DropdownMenuItem(value: 'Carro', child: Text('Carros')),
                    DropdownMenuItem(value: 'Caminhão', child: Text('Caminhões')),
                    DropdownMenuItem(value: 'Moto', child: Text('Motos')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedCategory = value!);
                    _applyFilters();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedEvent,
                  dropdownColor: Colors.white,
                  style: const TextStyle(color: Color(0xFF1e293b), fontSize: 11),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFe2e8f0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFe2e8f0)),
                    ),
                  ),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(
                      value: 'all',
                      child: Text('Todos', overflow: TextOverflow.ellipsis),
                    ),
                    ...uniqueEvents.map((event) => DropdownMenuItem(
                          value: event,
                          child: Text(
                            _formatEventDate(event!),
                            overflow: TextOverflow.ellipsis,
                          ),
                        )),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedEvent = value!);
                    _applyFilters();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesList() {
    if (_filteredVehicles.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum veículo encontrado',
          style: TextStyle(color: Color(0xFF64748b), fontSize: 16),
        ),
      );
    }

    final grouped = _groupByEventDate();
    final sortedDates = grouped.keys.toList()
      ..sort((a, b) {
        if (a == 'sem-data') return 1;
        if (b == 'sem-data') return -1;
        return b.compareTo(a);
      });

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: sortedDates.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == sortedDates.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF001C49)),
            ),
          );
        }

        final eventDate = sortedDates[index];
        final vehicles = grouped[eventDate]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF001C49).withOpacity(0.05),
                border: Border.all(color: const Color(0xFF001C49).withOpacity(0.1)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Evento: ${_formatEventDate(eventDate)}',
                      style: const TextStyle(
                        color: Color(0xFF001C49),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF001C49).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${vehicles.length}',
                      style: const TextStyle(
                        color: Color(0xFF001C49),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ...vehicles.map((vehicle) => VehicleCard(
                  vehicle: vehicle,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VehicleDetailScreen(vehicle: vehicle),
                      ),
                    );
                  },
                )),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}