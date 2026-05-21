import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/models/queue_system.dart';
import '../providers/queue_provider.dart';
import '../widgets/neumorphic_components.dart';
import 'pdf_preview_modal.dart';
import '../../utils/pdf_service.dart';

class ResultsPage extends StatelessWidget {
  final String modelType;
  final double lambda;
  final double mu;
  final int s;

  const ResultsPage({
    super.key,
    required this.modelType,
    required this.lambda,
    required this.mu,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    final formattedModel = modelType == 'mm1' ? 'M/M/1' : 'M/M/s';
    
    return Scaffold(
      backgroundColor: const Color(0xFF222222),
      body: SafeArea(
        child: Consumer<QueueProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFFF8A00)));
            }

            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildAppBar(context, provider.result, formattedModel),
                      const SizedBox(height: 32),
                      if (provider.errorMessage != null)
                        Expanded(child: _buildErrorState(provider.errorMessage!))
                      else if (provider.result == null)
                        const Expanded(child: Center(child: Text("No hay resultados", style: TextStyle(color: Colors.white))))
                      else ...[
                        _buildHeader(provider.result!, formattedModel),
                        const SizedBox(height: 32),
                        Expanded(
                          child: SingleChildScrollView(
                            child: _buildGrid(provider.result!),
                          ),
                        ),
                      ],
                      const SizedBox(height: 100), // Space for bottom bar
                    ],
                  ),
                ),
                if (provider.result != null && provider.errorMessage == null)
                  Positioned(
                    bottom: 32,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: _buildBottomBar(context, provider.result!, formattedModel),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        NeumorphicOuter(
          padding: const EdgeInsets.all(32),
          borderRadius: 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Color(0xFFFF4C4C), size: 64),
              const SizedBox(height: 16),
              Text(
                'Error de Cálculo',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar(BuildContext context, QueueSystem? res, String formattedModel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Text(
            '← Parámetros',
            style: GoogleFonts.inter(
              color: const Color(0xFFFF8A00),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (res != null)
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => PdfPreviewModal(
                  system: res,
                  modelType: formattedModel,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFFF8A00), width: 1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined, color: Color(0xFFFF8A00), size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Exportar PDF',
                    style: GoogleFonts.inter(
                      color: const Color(0xFFFF8A00),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(QueueSystem res, String formattedModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resultados',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Modelo $formattedModel · ρ = ${res.rho.toStringAsFixed(3)}',
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.5),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(QueueSystem res) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _buildResultCard('UTILIZACIÓN P', res.rho),
        _buildResultCard('PROB. VACÍO P₀', res.p0),
        _buildResultCard('LONG. COLA LQ', res.lq),
        _buildResultCard('LONG. SISTEMA LS', res.ls),
        _buildResultCard('TIEMPO COLA WQ', res.wq),
        _buildResultCard('TIEMPO SIST. WS', res.ws),
      ],
    );
  }

  Widget _buildResultCard(String label, double value) {
    return NeumorphicOuter(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.5),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            value.toStringAsFixed(3),
            style: GoogleFonts.inter(
              color: const Color(0xFFFF8A00),
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, QueueSystem res, String formattedModel) {
    return NeumorphicOuter(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      borderRadius: 30,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.refresh, color: Color(0xFFFF8A00), size: 24),
                const SizedBox(height: 4),
                Text(
                  'Recalcular',
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Container(
            width: 1,
            height: 30,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(width: 24),
          GestureDetector(
            onTap: () async {
              await PdfService.generateAndSharePdf(res, formattedModel);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.share_outlined, color: Colors.white.withOpacity(0.5), size: 24),
                const SizedBox(height: 4),
                Text(
                  'Compartir',
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
