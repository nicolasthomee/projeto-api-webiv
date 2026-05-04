import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/moeda_provider.dart';
import '../../widgets/status_card.dart';

class MoedaScreen extends StatefulWidget {
  const MoedaScreen({super.key});

  @override
  State<MoedaScreen> createState() => _MoedaScreenState();
}

class _MoedaScreenState extends State<MoedaScreen> {
  final TextEditingController _valorController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }

  void _converter(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      final valor = double.tryParse(
        _valorController.text.trim().replaceAll(',', '.'),
      );
      if (valor != null) {
        context.read<MoedaProvider>().converter(valor);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF00BFA5);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Conversor de Moedas'),
        backgroundColor: purple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            context.read<MoedaProvider>().limpar();
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Consumer<MoedaProvider>(
          builder: (context, provider, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const Text(
                  'Selecione as moedas e\ninforme o valor:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // Seleção de moedas
                Row(
                  children: [
                    Expanded(
                      child: _MoedaDropdown(
                        label: 'De',
                        value: provider.moedaDe,
                        color: purple,
                        onChanged: (val) {
                          if (val != null) provider.setMoedaDe(val);
                        },
                      ),
                    ),
                    GestureDetector(
                      onTap: provider.trocarMoedas,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: purple.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.swap_horiz_rounded,
                          color: purple,
                          size: 24,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _MoedaDropdown(
                        label: 'Para',
                        value: provider.moedaPara,
                        color: purple,
                        onChanged: (val) {
                          if (val != null) provider.setMoedaPara(val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Campo de valor
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _valorController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Valor',
                          hintText: 'Ex: 100.00',
                          prefixIcon: Icon(Icons.attach_money_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Informe um valor';
                          }
                          final parsed = double.tryParse(
                            value.trim().replaceAll(',', '.'),
                          );
                          if (parsed == null || parsed <= 0) {
                            return 'Valor inválido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: provider.status == MoedaStatus.loading
                              ? null
                              : () => _converter(context),
                          icon: provider.status == MoedaStatus.loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.currency_exchange_rounded),
                          label: Text(
                            provider.status == MoedaStatus.loading
                                ? 'Convertendo...'
                                : 'Converter',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Resultado
                _buildResultado(provider, purple),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildResultado(MoedaProvider provider, Color color) {
    switch (provider.status) {
      case MoedaStatus.idle:
        return const StatusCard(
          icon: Icons.currency_exchange_rounded,
          message: 'Selecione as moedas e informe o valor para converter.',
          color: Color(0xFF00BFA5),
        );

      case MoedaStatus.loading:
        return const Center(
          child: Padding(
            padding: EdgeInsets.only(top: 40),
            child: CircularProgressIndicator(color: Color(0xFF00BFA5)),
          ),
        );

      case MoedaStatus.error:
        return StatusCard(
          icon: Icons.error_outline_rounded,
          message: provider.errorMessage,
          color: Colors.redAccent,
          isError: true,
        );

      case MoedaStatus.success:
        final res = provider.resultado!;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                '${res.valor.toStringAsFixed(2)} ${res.de}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              const Icon(Icons.arrow_downward_rounded, color: Color(0xFF00BFA5), size: 28),
              const SizedBox(height: 8),
              Text(
                '${res.resultadoFormatado} ${res.para}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF00BFA5),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '1 ${res.de} = ${(res.resultado / res.valor).toStringAsFixed(4)} ${res.para}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _MoedaDropdown extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final ValueChanged<String?> onChanged;

  const _MoedaDropdown({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.4), width: 1.5),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            icon: Icon(Icons.keyboard_arrow_down_rounded, color: color),
            items: MoedaProvider.moedasDisponiveis
                .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
