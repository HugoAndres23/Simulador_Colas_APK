import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../domain/models/queue_system.dart';

class PdfService {
  static Future<void> generateAndPrintPdf(QueueSystem system, String modelType) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Resultados de Simulacion - QueueSim lambda-mu', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Tipo de Sistema: $modelType', style: pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 10),
              pw.Text('Parametros de Entrada:', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.Bullet(text: 'Tasa de llegada (lambda): ${system.lambda.toStringAsFixed(2)}'),
              pw.Bullet(text: 'Tasa de servicio (mu): ${system.mu.toStringAsFixed(2)}'),
              pw.Bullet(text: 'Servidores (s): ${system.s}'),
              pw.SizedBox(height: 30),
              pw.Text('Resultados Obtenidos y Ecuaciones:', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              
              _buildResultRow('Utilizacion (rho)', system.rho, 'rho = lambda / (s * mu)'),
              pw.SizedBox(height: 10),
              
              _buildResultRow('Prob. Sistema Vacio (P0)', system.p0, 
                  modelType == 'M/M/1' ? 'P0 = 1 - rho' : 'P0 = [ Sum (lambda/mu)^n / n! + ((lambda/mu)^s / s!) * (1 / (1-rho)) ]^-1'),
              pw.SizedBox(height: 10),
              
              _buildResultRow('Clientes en Cola (Lq)', system.lq, 
                  modelType == 'M/M/1' ? 'Lq = lambda^2 / (mu(mu - lambda))' : 'Lq = (P0 * (lambda/mu)^s * rho) / (s! * (1-rho)^2)'),
              pw.SizedBox(height: 10),
              
              _buildResultRow('Clientes en Sistema (Ls)', system.ls, 'Ls = Lq + (lambda/mu)'),
              pw.SizedBox(height: 10),
              
              _buildResultRow('Tiempo en Cola (Wq)', system.wq, 'Wq = Lq / lambda'),
              pw.SizedBox(height: 10),
              
              _buildResultRow('Tiempo en Sistema (Ws)', system.ws, 'Ws = Wq + (1/mu)'),
              
              pw.Spacer(),
              pw.Divider(),
              pw.Center(
                child: pw.Text('Generado por QueueSim lambda-mu', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Reporte_Simulacion.pdf',
    );
  }

  static pw.Widget _buildResultRow(String label, double value, String equation) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              pw.Text(value.toStringAsFixed(4), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.blue700)),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Text('Ecuacion: $equation', style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic, color: PdfColors.grey700)),
        ],
      ),
    );
  }
}
