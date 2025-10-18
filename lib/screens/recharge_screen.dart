import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../services/auth_service.dart';
import '../services/payment_service.dart';

// Versão sem Scaffold para usar dentro do MainScaffold
class RechargeScreenContent extends StatefulWidget {
  const RechargeScreenContent({Key? key}) : super(key: key);

  @override
  State<RechargeScreenContent> createState() => _RechargeScreenContentState();
}

class _RechargeScreenContentState extends State<RechargeScreenContent> {
  int _selectedAmount = 1000;
  final List<int> _amountOptions = [1000, 2000, 5000, 10000];
  final PaymentService _paymentService = PaymentService();
  Timer? _paymentCheckTimer;

  @override
  void dispose() {
    _paymentCheckTimer?.cancel();
    super.dispose();
  }

  double _getCredits(int amount) {
    return amount / 1000.0;
  }

  Future<void> _generatePix() async {
    final authService = context.read<AuthService>();
    final user = authService.currentUser;

    if (user == null) {
      _showToast('Você precisa estar logado', false);
      return;
    }

    if (user.cpf == null || user.cpf!.isEmpty) {
      _showToast('Complete seu cadastro com CPF antes de fazer recargas', false);
      return;
    }

    final purchase = await _paymentService.requestRecharge(_selectedAmount);

    if (purchase != null && mounted) {
      _showPixModal(purchase);
    } else if (mounted) {
      _showToast('Erro ao gerar PIX', false);
    }
  }

  void _showPixModal(Map<String, dynamic> purchase) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1e293b),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pagamento via PIX',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                _paymentCheckTimer?.cancel();
                Navigator.pop(context);
              },
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Valor
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF10b981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Valor a pagar',
                      style: TextStyle(color: Color(0xFFcbd5e1), fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'R\$ ${purchase['amount'].toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFF10b981),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '= ${purchase['credits'].toStringAsFixed(1)} créditos',
                      style: const TextStyle(color: Color(0xFFcbd5e1), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // QR Code (se disponível)
              if (purchase['qr_code_image'] != null) ...[
                const Text(
                  'Escaneie o QR Code',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF3b82f6), width: 3),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -285,
                          right: 25,
                          child: Image.network(
                            purchase['qr_code_image'],
                            width: 550,
                            height: 650,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                child: const Center(
                                  child: Icon(
                                    Icons.qr_code,
                                    size: 100,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Código Copia e Cola
              if (purchase['copy_paste_code'] != null) ...[
                const Text(
                  'PIX Copia e Cola',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0f172a),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    purchase['copy_paste_code'],
                    style: const TextStyle(
                      color: Color(0xFFcbd5e1),
                      fontSize: 10,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: purchase['copy_paste_code']),
                    );
                    _showToast('Código PIX copiado!', true);
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copiar Código'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3b82f6),
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Instruções
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3b82f6).withOpacity(0.1),
                  border: Border.all(color: const Color(0xFF3b82f6).withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF3b82f6), size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Como pagar',
                          style: TextStyle(
                            color: Color(0xFF3b82f6),
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '1. Abra o app do seu banco\n'
                      '2. Escolha "Pagar com PIX"\n'
                      '3. Escaneie o QR Code ou cole o código\n'
                      '4. Confirme o pagamento de R\$ ${purchase['amount'].toStringAsFixed(2)}\n'
                      '5. Aguarde até 5 minutos',
                      style: const TextStyle(
                        color: Color(0xFFcbd5e1),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Inicia verificação de pagamento
    _startPaymentPolling(purchase['id']);
  }

  void _startPaymentPolling(String purchaseId) {
    _paymentCheckTimer?.cancel();

    _paymentCheckTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      final result = await _paymentService.checkPayment(purchaseId);

      if (result != null && result['status'] == 'paid') {
        timer.cancel();

        if (mounted) {
          // Atualiza créditos do usuário
          await context.read<AuthService>().checkAuth();

          Navigator.pop(context); // Fecha o modal
          _showToast(
            'Pagamento confirmado! ${result['credits_added'].toStringAsFixed(1)} créditos adicionados',
            true,
          );
        }
      }
    });

    // Cancela após 5 minutos
    Future.delayed(const Duration(minutes: 5), () {
      _paymentCheckTimer?.cancel();
    });
  }

  void _showToast(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;

    return Container(
      color: Colors.grey[50],
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Saldo atual
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF001C49), Color(0xFF003d82)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    'Saldo Atual',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user != null ? user.credits.toStringAsFixed(1) : '0.0',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'créditos disponíveis',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Escolha o Valor',
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Opções de valor
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: _amountOptions.map((amount) {
                final isSelected = amount == _selectedAmount;
                return GestureDetector(
                  onTap: () => setState(() => _selectedAmount = amount),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF001C49).withOpacity(0.1)
                          : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF001C49)
                            : Colors.grey[300]!,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: const Color(0xFF001C49).withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ] : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'R\$ ${(amount / 1000).toStringAsFixed(0)}k',
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF001C49) : Colors.grey[800],
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_getCredits(amount).toStringAsFixed(0)} ${_getCredits(amount) == 1 ? 'crédito' : 'créditos'}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFdbeafe),
                border: Border.all(color: const Color(0xFF001C49).withOpacity(0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: Color(0xFF001C49), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Como funciona',
                        style: TextStyle(
                          color: Colors.grey[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• R\$ 1.000,00 = 1 crédito\n'
                    '• Use créditos para fazer propostas\n'
                    '• Pagamento instantâneo via PIX\n'
                    '• Confirmação em até 5 minutos',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Botão
            ElevatedButton.icon(
              onPressed: _generatePix,
              icon: const Icon(Icons.pix),
              label: Text('Gerar PIX - R\$ ${(_selectedAmount / 1000).toStringAsFixed(0)}k'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10b981),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Versão original com Scaffold (para navegação direta)
class RechargeScreen extends StatelessWidget {
  const RechargeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f172a),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1e293b),
        elevation: 0,
        title: const Text(
          'Recarregar Créditos',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const RechargeScreenContent(),
    );
  }
}