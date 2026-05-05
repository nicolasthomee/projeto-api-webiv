import 'package:app_api/services/cep_service.dart';
import 'package:flutter/material.dart';

class CepPage extends StatefulWidget {
  const CepPage({super.key});

  @override
  State<CepPage> createState() => _CepPageState();
}

class _CepPageState extends State<CepPage> {
  final TextEditingController _controller = TextEditingController();
  Map<String, dynamic>? _result;
  bool _isLoading = false;
  bool _notFound = false;

  Future<void> _search() async {
    final cep = _controller.text.trim();
    if (cep.isEmpty) return;

    setState(() {
      _isLoading = true;
      _result = null;
      _notFound = false;
    });

    final data = await CepService.fetchCep(cep);

    setState(() {
      _isLoading = false;
      if (data != null) {
        _result = data;
      } else {
        _notFound = true;
      }
    });
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.pinkAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 15),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: value ?? '-'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pinkAccent[100],
      appBar: AppBar(
        backgroundColor: Colors.black54,
        title: Text(
          'Consulta de CEP',
          style: TextStyle(color: Colors.grey[100]),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.location_on, size: 60, color: Colors.pinkAccent),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Digite o CEP',
                      hintText: '00000-000',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _search,
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                      backgroundColor: Colors.pinkAccent,
                    ),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(),
                  ],
                  if (_notFound) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'CEP não encontrado.',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 8),
                    _infoRow(Icons.pin_drop, 'CEP', _result!['cep']),
                    _infoRow(Icons.home, 'Logradouro', _result!['logradouro']),
                    _infoRow(Icons.more_horiz, 'Complemento', _result!['complemento']?.isEmpty == true ? null : _result!['complemento']),
                    _infoRow(Icons.location_city, 'Bairro', _result!['bairro']),
                    _infoRow(Icons.apartment, 'Cidade', _result!['localidade']),
                    _infoRow(Icons.map, 'Estado', _result!['estado']),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
