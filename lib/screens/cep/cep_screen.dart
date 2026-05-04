import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cep_provider.dart';
import '../../widgets/info_row.dart';
import '../../widgets/status_card.dart';

class CepScreen extends StatefulWidget {
  const CepScreen({super.key});

  @override
  State<CepScreen> createState() => _CepScreenState();
}

class _CepScreenState extends State<CepScreen> {
  final TextEditingController _cepController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _cepController.dispose();
    super.dispose();
  }

  void _buscar(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      context.read<CepProvider>().buscarCep(_cepController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Consulta de CEP'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            context.read<CepProvider>().limpar();
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Digite o CEP para buscar\no endereço completo:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cepController,
                      keyboardType: TextInputType.number,
                      maxLength: 9,
                      decoration: const InputDecoration(
                        labelText: 'CEP',
                        hintText: '00000-000',
                        prefixIcon: Icon(Icons.location_on_outlined),
                        counterText: '',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Informe um CEP';
                        }
                        final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                        if (digits.length != 8) {
                          return 'CEP deve ter 8 dígitos';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    child: Consumer<CepProvider>(
                      builder: (context, provider, _) {
                        return ElevatedButton(
                          onPressed: provider.status == CepStatus.loading
                              ? null
                              : () => _buscar(context),
                          child: provider.status == CepStatus.loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Buscar'),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Consumer<CepProvider>(
              builder: (context, provider, _) {
                switch (provider.status) {
                  case CepStatus.idle:
                    return const StatusCard(
                      icon: Icons.search_rounded,
                      message: 'Informe um CEP acima para buscar.',
                      color: Color(0xFF6C63FF),
                    );

                  case CepStatus.loading:
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: CircularProgressIndicator(
                          color: Color(0xFF6C63FF),
                        ),
                      ),
                    );

                  case CepStatus.error:
                    return StatusCard(
                      icon: Icons.error_outline_rounded,
                      message: provider.errorMessage,
                      color: Colors.redAccent,
                      isError: true,
                    );

                  case CepStatus.success:
                    final cep = provider.cepModel!;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6C63FF).withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6C63FF).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.location_on_rounded,
                                  color: Color(0xFF6C63FF),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Endereço encontrado',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF222222),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 28),
                          InfoRow(label: 'CEP', value: cep.cep),
                          InfoRow(label: 'Logradouro', value: cep.logradouro.isNotEmpty ? cep.logradouro : '—'),
                          InfoRow(label: 'Bairro', value: cep.bairro.isNotEmpty ? cep.bairro : '—'),
                          InfoRow(label: 'Cidade', value: cep.cidade),
                          InfoRow(label: 'Estado', value: '${cep.estado} (${cep.uf})'),
                        ],
                      ),
                    );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
