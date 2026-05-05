import 'package:app_api/services/currency_service.dart';
import 'package:flutter/material.dart';

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  final TextEditingController _valueController = TextEditingController();
  String _fromCurrency = 'USD';
  String _toCurrency = 'BRL';
  double? _result;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _convert() async {
    final raw = _valueController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw);
    if (value == null || value <= 0) return;

    setState(() {
      _isLoading = true;
      _result = null;
      _errorMessage = null;
    });

    final converted = await CurrencyService.convert(
      from: _fromCurrency,
      to: _toCurrency,
      value: value,
    );

    setState(() {
      _isLoading = false;
      if (converted.result != null) {
        _result = converted.result;
      } else {
        _errorMessage = converted.error ?? 'Erro desconhecido';
      }
    });
  }

  Widget _currencyDropdown(String value, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      items: CurrencyService.currencies.map((c) {
        return DropdownMenuItem(value: c['code'], child: Text(c['label']!));
      }).toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pinkAccent[100],
      appBar: AppBar(
        backgroundColor: Colors.black54,
        title: Text(
          'Conversor de Moedas',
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.currency_exchange, size: 60, color: Colors.pinkAccent),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _valueController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Valor',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    onSubmitted: (_) => _convert(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('De:', style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            _currencyDropdown(_fromCurrency, (v) {
                              if (v != null) setState(() => _fromCurrency = v);
                            }),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                        child: GestureDetector(
                          onTap: () => setState(() {
                            final tmp = _fromCurrency;
                            _fromCurrency = _toCurrency;
                            _toCurrency = tmp;
                          }),
                          child: const Icon(Icons.swap_horiz, size: 32, color: Colors.pinkAccent),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Para:', style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            _currencyDropdown(_toCurrency, (v) {
                              if (v != null) setState(() => _toCurrency = v);
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _convert,
                    icon: const Icon(Icons.compare_arrows),
                    label: const Text('Converter'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: Colors.pinkAccent,
                    ),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(height: 20),
                    const Center(child: CircularProgressIndicator()),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      '${_valueController.text} $_fromCurrency =',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_result!.toStringAsFixed(2)} $_toCurrency',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent,
                      ),
                    ),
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
