import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const String _token = '26146|A5BaIj7trUA5wOR1X3hPCxPzwBNwXpg5';

  static const List<Map<String, String>> currencies = [
    {'code': 'USD', 'label': 'Dólar (USD)'},
    {'code': 'EUR', 'label': 'Euro (EUR)'},
    {'code': 'GBP', 'label': 'Libra (GBP)'},
    {'code': 'BRL', 'label': 'Real (BRL)'},
    {'code': 'ARS', 'label': 'Peso Argentino (ARS)'},
    {'code': 'JPY', 'label': 'Iene (JPY)'},
    {'code': 'CAD', 'label': 'Dólar Canadense (CAD)'},
    {'code': 'AUD', 'label': 'Dólar Australiano (AUD)'},
  ];

  static Future<({double? result, String? error})> convert({
    required String from,
    required String to,
    required double value,
  }) async {
    if (from == to) return (result: value, error: null);
    try {
      final symbol = '${from}_$to';
      final uri = Uri.https(
        'api.invertexto.com',
        '/v1/currency/$symbol',
        {'token': _token},
      );
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rate = (data[symbol]?['price'] as num?)?.toDouble();
        if (rate == null) {
          return (result: null, error: 'Campo inválido: ${response.body}');
        }
        return (result: rate * value, error: null);
      }
      return (result: null, error: 'HTTP ${response.statusCode}: ${response.body}');
    } catch (e) {
      return (result: null, error: e.toString());
    }
  }
}
