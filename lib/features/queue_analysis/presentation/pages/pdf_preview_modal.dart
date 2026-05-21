import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/models/queue_system.dart';
import '../../utils/pdf_service.dart';

class PdfPreviewModal extends StatelessWidget {
  final QueueSystem system;
  final String modelType;

  const PdfPreviewModal({
    super.key,
    required this.system,
    required this.modelType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          const SizedBox(height: 24),
          Flexible(
            child: SingleChildScrollView(
              child: _buildPdfPaper(),
            ),
          ),
          const SizedBox(height: 24),
          _buildActions(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Vista previa PDF',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.close, color: Colors.white.withOpacity(0.6), size: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildPdfPaper() {
    final sLabel = modelType == 'M/M/1' ? '1' : system.s.toString();
    final modelLabel = modelType == 'M/M/1' ? 'M/M/1' : 'M/M/$sLabel';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Análisis de Teoría de Colas',
            style: GoogleFonts.merriweather(
              color: const Color(0xFF222222),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Modelo $modelLabel · λ = ${system.lambda.toStringAsFixed(1)} · μ = ${system.mu.toStringAsFixed(1)} · s = $sLabel',
            style: GoogleFonts.inter(
              color: const Color(0xFF888888),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFEEEEEE)),
          const SizedBox(height: 16),
          
          _buildPdfRow('Utilización (ρ)', system.rho, 'ρ = λ / (s·μ)'),
          const Divider(color: Color(0xFFF5F5F5)),
          
          _buildPdfRow(
            'Prob. Sistema Vacío (P₀)', 
            system.p0, 
            modelType == 'M/M/1' ? 'P₀ = 1 - ρ' : 'P₀ = [Σ(r^n/n!) + r^s/(s!·(1-ρ))]⁻¹'
          ),
          const Divider(color: Color(0xFFF5F5F5)),
          
          _buildPdfRow(
            'Longitud de Cola (Lq)', 
            system.lq, 
            modelType == 'M/M/1' ? 'Lq = ρ² / (1-ρ)' : 'Lq = P₀(λ/μ)^s·ρ / (s!·(1-ρ)³)'
          ),
          const Divider(color: Color(0xFFF5F5F5)),
          
          _buildPdfRow('Longitud del Sistema (Ls)', system.ls, 'Ls = Lq + λ/μ'),
          const Divider(color: Color(0xFFF5F5F5)),
          
          _buildPdfRow('Tiempo en Cola (Wq)', system.wq, 'Wq = Lq / λ'),
          const Divider(color: Color(0xFFF5F5F5)),
          
          _buildPdfRow('Tiempo en Sistema (Ws)', system.ws, 'Ws = Ls / λ'),
          
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Generado por erlang - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
              style: GoogleFonts.inter(
                color: const Color(0xFFBBBBBB),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfRow(String label, double value, String formula) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    color: const Color(0xFF333333),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formula,
                  style: GoogleFonts.inter(
                    color: const Color(0xFFAAAAAA),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value.toStringAsFixed(4),
            style: GoogleFonts.inter(
              color: const Color(0xFFFF8A00),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
            PdfService.generateAndPrintPdf(system, modelType);
          },
          child: Container(
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFF8A00),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF8A00).withOpacity(0.3),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.description_outlined, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Guardar PDF',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(color: const Color(0xFF444444)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                'Cancelar',
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
