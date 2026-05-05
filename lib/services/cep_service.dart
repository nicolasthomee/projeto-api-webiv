import 'dart:convert';
import 'package:http/http.dart' as http;

class CepService {
  static Future<Map<String, dynamic>?> fetchCep(String cep) async {
    try {
      final cleaned = cep.replaceAll(RegExp(r'\D'), '');
      final response = await http.get(
        Uri.parse('https://viacep.com.br/ws/$cleaned/json/'),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['erro'] == true) return null;
        return data;
      }
      return null;
    } catch (e) {
      print('Erro CEP API: $e');
      return null;
    }
  }
}
