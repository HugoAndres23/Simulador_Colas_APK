import 'dart:math';

/// Entidad de dominio que encapsula la lógica matemática de Teoría de Colas.
class QueueSystem {
  final double lambda; // Tasa de llegada (clientes/unidad de tiempo)
  final double mu;     // Tasa de servicio (clientes/unidad de tiempo por servidor)
  final int s;         // Número de servidores

  QueueSystem({
    required this.lambda,
    required this.mu,
    required this.s,
  }) {
    if (lambda <= 0 || mu <= 0 || s <= 0) {
      throw ArgumentError('Los parámetros lambda, mu y s deben ser estrictamente mayores a cero.');
    }
    if (rho >= 1.0) {
      throw ArgumentError(
        'Sistema inestable (rho >= 1). La tasa de llegada excede la capacidad total de servicio del sistema.',
      );
    }
  }

  /// Factor de utilización del sistema (rho)
  /// Representa la fracción de tiempo que los servidores están ocupados.
  double get rho => lambda / (s * mu);

  /// Probabilidad de que el sistema esté vacío (P0)
  /// Utiliza la fórmula general para M/M/s.
  double get p0 {
    if (s == 1) {
      return 1.0 - rho; // Optimización directa para M/M/1
    } else {
      double sum = 0.0;
      for (int n = 0; n < s; n++) {
        sum += (pow(lambda / mu, n).toDouble()) / _factorial(n);
      }
      double lastTerm = (pow(lambda / mu, s).toDouble()) / (_factorial(s) * (1.0 - rho));
      return 1.0 / (sum + lastTerm);
    }
  }

  /// Número esperado de clientes en la cola (Lq)
  double get lq {
    if (s == 1) {
      // Optimización directa para M/M/1: Lq = lambda^2 / (mu * (mu - lambda))
      return pow(lambda, 2).toDouble() / (mu * (mu - lambda)); 
    } else {
      // Fórmula para M/M/s
      return (p0 * pow(lambda / mu, s).toDouble() * rho) / (_factorial(s) * pow(1.0 - rho, 2).toDouble());
    }
  }

  /// Número esperado de clientes en el sistema (Ls)
  /// Ls = Lq + (lambda / mu)
  double get ls => lq + (lambda / mu);

  /// Tiempo esperado en la cola (Wq)
  /// Wq = Lq / lambda
  double get wq => lq / lambda;

  /// Tiempo esperado en el sistema (Ws)
  /// Ws = Wq + (1 / mu)
  double get ws => wq + (1.0 / mu);

  /// Utilidad matemática: Cálculo de factorial usando double para evitar desbordamientos.
  double _factorial(int n) {
    double result = 1.0;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }
}
