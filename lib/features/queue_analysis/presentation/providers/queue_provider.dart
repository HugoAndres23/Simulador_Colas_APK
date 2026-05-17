import 'package:flutter/material.dart';
import '../../domain/models/queue_system.dart';

class QueueProvider with ChangeNotifier {
  QueueSystem? _result;
  String? _errorMessage;
  bool _isLoading = false;

  QueueSystem? get result => _result;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  void calculate({
    required double lambda,
    required double mu,
    required int s,
  }) {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _result = QueueSystem(lambda: lambda, mu: mu, s: s);
    } on ArgumentError catch (e) {
      _result = null;
      _errorMessage = e.message?.toString() ?? 'Error de parámetros';
    } catch (e) {
      _result = null;
      _errorMessage = 'Ocurrió un error inesperado: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _result = null;
    _errorMessage = null;
    notifyListeners();
  }
}
