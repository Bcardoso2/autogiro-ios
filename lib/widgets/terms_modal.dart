import 'package:flutter/material.dart';

class TermsModal extends StatefulWidget {
  final Future<void> Function() onAccept;

  const TermsModal({Key? key, required this.onAccept}) : super(key: key);

  @override
  State<TermsModal> createState() => _TermsModalState();
}

class _TermsModalState extends State<TermsModal> {
  final ScrollController _scrollController = ScrollController();
  bool _hasScrolledToBottom = false;
  bool _isAccepting = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 50) {
      if (!_hasScrolledToBottom) {
        setState(() => _hasScrolledToBottom = true);
      }
    }
  }

  Future<void> _handleAccept() async {
    setState(() => _isAccepting = true);
    
    try {
      await widget.onAccept();
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao aceitar termos: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isAccepting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          decoration: BoxDecoration(
            color: const Color(0xFF1e293b),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF3b82f6).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3b82f6), Color(0xFF8b5cf6)],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Termos de Uso',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Scroll indicator
              if (!_hasScrolledToBottom)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: const Color(0xFFf59e0b).withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.arrow_downward,
                        color: Color(0xFFf59e0b),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Role até o final para aceitar',
                        style: TextStyle(
                          color: Color(0xFFf59e0b),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSection(
                        '1. ACEITE E VINCULAÇÃO',
                        'Ao acessar e utilizar o aplicativo AutoGiro, o usuário declara estar ciente e de acordo com os presentes Termos, sendo a utilização do App considerada como aceite integral e irrevogável das condições aqui previstas.',
                      ),
                      _buildSection(
                        '2. EVENTOS E PARTICIPAÇÃO',
                        '• Os eventos com ofertas de veículos acontecem de terça a sexta-feira.\n\n'
                        '• Para habilitar a participação e realizar lances, o usuário deverá efetuar um PIX de R\$ 1.000,00 (mil reais) por veículo, a título de sinal:\n\n'
                        '  ✓ O valor do sinal será abatido do preço final caso o veículo seja arrematado.\n'
                        '  ♻ Caso o veículo não seja arrematado, o valor do sinal será devolvido automaticamente à conta do usuário no App AutoGiro, podendo ser reaproveitado em novos lances.',
                      ),
                      _buildSection(
                        '3. PAGAMENTO',
                        '• O valor final do veículo corresponderá ao preço arrematado acrescido da comissão de 4% (quatro por cento) da AutoGiro.\n\n'
                        '• O pagamento poderá ocorrer:\n'
                        '  - Diretamente ao banco e comissão à parte para a AutoGiro; ou\n'
                        '  - Integralmente à AutoGiro, com o recibo (ATPV-e) sendo emitido em nome da AutoGiro.\n\n'
                        '• O pagamento somente será exigido após a aprovação do lance pelo banco/financeira.',
                      ),
                      _buildSection(
                        '4. RETIRADA E TRANSFERÊNCIA',
                        '• Após o pagamento, o banco libera o veículo em até 48 horas.\n\n'
                        '• O prazo de entrega do recibo (ATPV-e) será de acordo com o banco responsável.\n\n'
                        '• A AutoGiro acompanha o processo até a emissão do ATPV-e e entrega final ao comprador.\n\n'
                        '4.1 Exceções de Transferência:\n'
                        '• Pátio 1: Todos veículos devem ser transferidos para a AutoGiro antes da transferência ao comprador.\n\n'
                        '• Pátio 2:\n'
                        '  - Bradesco: veículos só podem ser transferidos para a AutoGiro e somente depois ao comprador.\n'
                        '  - Banco C6: transferência direta para CNPJ ou via AutoGiro.\n'
                        '  - Demais bancos: transferência direta do banco para o comprador.\n\n'
                        '• Custos de deslocamento, transporte e vistorias são de responsabilidade do comprador.',
                      ),
                      _buildSection(
                        '5. RESPONSABILIDADES SOBRE MULTAS',
                        '• Multas até R\$ 300,00: responsabilidade do comprador.\n'
                        '• Multas acima de R\$ 300,00: responsabilidade da financeira.\n'
                        '• Despesas de transferência, vistorias e transporte são de responsabilidade exclusiva do comprador.',
                      ),
                      _buildSection(
                        '6. LIMITAÇÃO DE RESPONSABILIDADE',
                        '• A AutoGiro atua exclusivamente como intermediadora entre as financeiras/bancos e os membros.\n'
                        '• A AutoGiro não fornece garantia mecânica, estrutural ou de funcionamento dos veículos.\n'
                        '• A AutoGiro não se responsabiliza por eventuais atrasos na emissão de documentos.',
                      ),
                      _buildSection(
                        '7. PLANOS E ASSINATURA',
                        '• O acesso às ofertas é condicionado à assinatura de plano ativo.\n'
                        '• O não pagamento implica no bloqueio imediato do acesso.\n'
                        '• Valores pagos não são reembolsáveis, salvo nos casos previstos pelo CDC.',
                      ),
                      _buildSection(
                        '8. CONFIDENCIALIDADE',
                        'É vedado ao usuário compartilhar, reproduzir ou divulgar informações da plataforma a terceiros não autorizados. O descumprimento implicará exclusão imediata, sem reembolso.',
                      ),
                      _buildSection(
                        '9. PROPRIEDADE INTELECTUAL',
                        'Todos os conteúdos do AutoGiro são de propriedade exclusiva da AutoGiro e protegidos por direitos autorais.',
                      ),
                      _buildSection(
                        '10. PRIVACIDADE E DADOS',
                        'Os dados fornecidos serão utilizados exclusivamente para cadastro, cobrança, comunicações e intermediação de ofertas.',
                      ),
                      _buildSection(
                        '11. FORO',
                        'Fica eleito o foro da comarca de São José dos Campos/SP para dirimir eventuais conflitos.',
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10b981).withOpacity(0.1),
                          border: Border.all(
                            color: const Color(0xFF10b981).withOpacity(0.3),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '✓ Ao clicar em "ACEITAR", você confirma que leu, entendeu e concorda com todas as cláusulas deste Termo.',
                          style: TextStyle(
                            color: Color(0xFF10b981),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Buttons
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0f172a),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (_hasScrolledToBottom && !_isAccepting) 
                            ? _handleAccept 
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10b981),
                          disabledBackgroundColor: const Color(0xFF334155),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isAccepting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                            : const Text(
                                'ACEITAR TERMOS',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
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
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF3b82f6),
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFFcbd5e1),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}