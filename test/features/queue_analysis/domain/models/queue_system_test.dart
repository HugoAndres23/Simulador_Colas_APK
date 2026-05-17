import 'package:flutter_test/flutter_test.dart';
import 'package:queue_analyzer_app/features/queue_analysis/domain/models/queue_system.dart';

void main() {
  group('QueueSystem M/M/1 Tests', () {
    test('Calculates M/M/1 values correctly', () {
      final system = QueueSystem(lambda: 2, mu: 3, s: 1);
      
      expect(system.rho, closeTo(0.666, 0.001));
      expect(system.p0, closeTo(0.333, 0.001));
      expect(system.lq, closeTo(1.333, 0.001));
      expect(system.ls, closeTo(2.0, 0.001));
      expect(system.wq, closeTo(0.666, 0.001));
      expect(system.ws, closeTo(1.0, 0.001));
    });

    test('Throws error for unstable M/M/1 system', () {
      expect(() => QueueSystem(lambda: 3, mu: 2, s: 1), throwsArgumentError);
    });
  });

  group('QueueSystem M/M/s Tests', () {
    test('Calculates M/M/s values correctly', () {
      // Ejemplo estándar: lambda=2, mu=3, s=2
      final system = QueueSystem(lambda: 2, mu: 3, s: 2);
      
      expect(system.rho, closeTo(0.333, 0.001));
      // Cálculos manuales para validación:
      // P0 = 1 / [ (1 + (2/3)^1/1! ) + ( (2/3)^2 / (2! * (1 - 0.333)) ) ]
      // P0 = 1 / [ 1 + 0.666 + (0.444 / (2 * 0.666)) ]
      // P0 = 1 / [ 1.666 + 0.333 ] = 1 / 2 = 0.5
      expect(system.p0, closeTo(0.5, 0.001));
    });
  });
}
