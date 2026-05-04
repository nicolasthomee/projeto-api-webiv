import 'package:flutter/material.dart';

import '../models/cep_model.dart';
import '../services/invertexto_service.dart';

enum CepStatus { idle, loading, success, error }

class CepProvider extends ChangeNotifier {
  final InvertextoService _service = InvertextoService();

  CepStatus _status = CepStatus.idle;
  CepModel? _cepModel;
  String _errorMessage = '';

  CepStatus get status => _status;
  CepModel? get cepModel => _cepModel;
  String get errorMessage => _errorMessage;

  Future<void> buscarCep(String cep) async {
    _status = CepStatus.loading;
    _cepModel = null;
    _errorMessage = '';
    notifyListeners();

    try {
      _cepModel = await _service.consultarCep(cep);
      _status = CepStatus.success;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = CepStatus.error;
    }

    notifyListeners();
  }

  void limpar() {
    _status = CepStatus.idle;
    _cepModel = null;
    _errorMessage = '';
    notifyListeners();
  }
}
