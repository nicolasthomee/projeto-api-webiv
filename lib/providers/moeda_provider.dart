import 'package:flutter/material.dart';

import '../models/moeda_model.dart';
import '../services/invertexto_service.dart';

enum MoedaStatus { idle, loading, success, error }

class MoedaProvider extends ChangeNotifier {
  final InvertextoService _service = InvertextoService();

  MoedaStatus _status = MoedaStatus.idle;
  MoedaModel? _resultado;
  String _errorMessage = '';

  // Seleção de moedas
  String _moedaDe = 'USD';
  String _moedaPara = 'BRL';

  MoedaStatus get status => _status;
  MoedaModel? get resultado => _resultado;
  String get errorMessage => _errorMessage;
  String get moedaDe => _moedaDe;
  String get moedaPara => _moedaPara;

  // Moedas disponíveis na API Invertexto
  static const List<String> moedasDisponiveis = [
    'USD', 'BRL', 'EUR', 'GBP', 'JPY', 'ARS', 'CLP', 'COP',
    'MXN', 'PYG', 'UYU', 'BOB', 'CAD', 'AUD', 'CHF', 'CNY',
  ];

  void setMoedaDe(String moeda) {
    _moedaDe = moeda;
    _resultado = null;
    _status = MoedaStatus.idle;
    notifyListeners();
  }

  void setMoedaPara(String moeda) {
    _moedaPara = moeda;
    _resultado = null;
    _status = MoedaStatus.idle;
    notifyListeners();
  }

  void trocarMoedas() {
    final temp = _moedaDe;
    _moedaDe = _moedaPara;
    _moedaPara = temp;
    _resultado = null;
    _status = MoedaStatus.idle;
    notifyListeners();
  }

  Future<void> converter(double valor) async {
    _status = MoedaStatus.loading;
    _resultado = null;
    _errorMessage = '';
    notifyListeners();

    try {
      _resultado = await _service.converterMoeda(
        de: _moedaDe,
        para: _moedaPara,
        valor: valor,
      );
      _status = MoedaStatus.success;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = MoedaStatus.error;
    }

    notifyListeners();
  }

  void limpar() {
    _status = MoedaStatus.idle;
    _resultado = null;
    _errorMessage = '';
    notifyListeners();
  }
}
