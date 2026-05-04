import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/cep_model.dart';
import '../models/moeda_model.dart';

class InvertextoService {
  Future<CepModel> consultarCep(String cep) async {
    final cepLimpo = cep.replaceAll(RegExp(r'[^0-9]'), '');

    if (cepLimpo.length != 8) {
      throw Exception('CEP deve ter 8 dígitos.');
    }

    final url = Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      if (json['erro'] == true || json['erro'] == 'true') {
        throw Exception('CEP não encontrado.');
      }

      return CepModel(
        cep: json['cep'] ?? '',
        logradouro: json['logradouro'] ?? '',
        bairro: json['bairro'] ?? '',
        cidade: json['localidade'] ?? '',
        estado: json['uf'] ?? '',
        uf: json['uf'] ?? '',
      );
    } else if (response.statusCode == 400) {
      throw Exception('CEP inválido.');
    } else {
      throw Exception('Erro ao consultar CEP (${response.statusCode}).');
    }
  }

  Future<MoedaModel> converterMoeda({
    required String de,
    required String para,
    required double valor,
  }) async {
    final url = Uri.parse('https://open.er-api.com/v6/latest/$de');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      if (json['result'] != 'success') {
        throw Exception('Erro ao obter taxas de câmbio.');
      }

      final rates = json['rates'] as Map<String, dynamic>;

      if (!rates.containsKey(para)) {
        throw Exception('Moeda "$para" não encontrada.');
      }

      final taxa = (rates[para] as num).toDouble();
      final resultado = taxa * valor;

      return MoedaModel(
        de: de,
        para: para,
        valor: valor,
        resultado: resultado,
        resultadoFormatado: resultado.toStringAsFixed(2),
      );
    } else {
      throw Exception('Erro ao converter moeda (${response.statusCode}).');
    }
  }
}
