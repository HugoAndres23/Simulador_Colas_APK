import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../domain/models/queue_system.dart';

class PdfService {
  static pw.Document _buildPdfDocument(QueueSystem system, String modelType) {
    final pdf = pw.Document();
    final sLabel = modelType == 'M/M/1' ? '1' : system.s.toString();
    final formattedModel = modelType == 'M/M/1' ? 'M/M/1' : 'M/M/$sLabel';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Analisis de Teoria de Colas',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#222222'),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Modelo $formattedModel · lambda = ${system.lambda.toStringAsFixed(1)} · mu = ${system.mu.toStringAsFixed(1)} · s = $sLabel',
                style: pw.TextStyle(
                  fontSize: 14,
                  color: PdfColor.fromHex('#888888'),
                ),
              ),
              pw.SizedBox(height: 24),
              pw.Divider(color: PdfColor.fromHex('#EEEEEE')),
              pw.SizedBox(height: 24),
              
              _buildPdfRow('Utilizacion (rho)', system.rho, 'rho = lambda / (s * mu)'),
              pw.Divider(color: PdfColor.fromHex('#F5F5F5')),
              
              _buildPdfRow(
                'Prob. Sistema Vacio (P0)', 
                system.p0, 
                modelType == 'M/M/1' ? 'P0 = 1 - rho' : 'P0 = [Sum(r^n/n!) + r^s/(s!*(1-rho))]^-1'
              ),
              pw.Divider(color: PdfColor.fromHex('#F5F5F5')),
              
              _buildPdfRow(
                'Longitud de Cola (Lq)', 
                system.lq, 
                modelType == 'M/M/1' ? 'Lq = rho^2 / (1-rho)' : 'Lq = P0(lambda/mu)^s * rho / (s! * (1-rho)^2)'
              ),
              pw.Divider(color: PdfColor.fromHex('#F5F5F5')),
              
              _buildPdfRow('Longitud del Sistema (Ls)', system.ls, 'Ls = Lq + lambda/mu'),
              pw.Divider(color: PdfColor.fromHex('#F5F5F5')),
              
              _buildPdfRow('Tiempo en Cola (Wq)', system.wq, 'Wq = Lq / lambda'),
              pw.Divider(color: PdfColor.fromHex('#F5F5F5')),
              
              _buildPdfRow('Tiempo en Sistema (Ws)', system.ws, 'Ws = Ls / lambda'),
              
              pw.Spacer(),
              pw.Center(
                child: pw.Text(
                  'Generado por erlang - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: pw.TextStyle(
                    fontSize: 12,
                    color: PdfColor.fromHex('#BBBBBB'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  static Future<void> generateAndPrintPdf(QueueSystem system, String modelType) async {
    final pdf = _buildPdfDocument(system, modelType);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Reporte_Simulacion.pdf',
    );
  }

  static Future<void> generateAndSharePdf(QueueSystem system, String modelType) async {
    final pdf = _buildPdfDocument(system, modelType);
    final bytes = await pdf.save();
    await Printing.sharePdf(bytes: bytes, filename: 'Reporte_Simulacion.pdf');
  }

  static pw.Widget _buildPdfRow(String label, double value, String formula) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 12),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  label,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#333333'),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  formula,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColor.fromHex('#AAAAAA'),
                  ),
                ),
              ],
            ),
          ),
          pw.Text(
            value.toStringAsFixed(4),
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#FF8A00'),
            ),
          ),
        ],
      ),
    );
  }
}

