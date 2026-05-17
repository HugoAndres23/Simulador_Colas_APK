import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/pdf_service.dart';
import '../providers/queue_provider.dart';

class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _formKey = GlobalKey<FormState>();
  final _lambdaController = TextEditingController(text: '5.0');
  final _muController = TextEditingController(text: '6.0');
  final _sController = TextEditingController(text: '1');
  
  String _modelType = 'mms'; // 'mm1', 'mms'

  @override
  void dispose() {
    _lambdaController.dispose();
    _muController.dispose();
    _sController.dispose();
    super.dispose();
  }

  void _onCalculate() {
    if (_formKey.currentState!.validate()) {
      int s = _modelType == 'mm1' ? 1 : int.parse(_sController.text);
      context.read<QueueProvider>().calculate(
        lambda: double.parse(_lambdaController.text),
        mu: double.parse(_muController.text),
        s: s,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      appBar: _buildAppBar(theme),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1440),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(theme),
                  const SizedBox(height: 48),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _buildModelSelectionPanel(theme)),
                        const SizedBox(width: 24),
                        Expanded(flex: 9, child: _buildVariablesPanel(theme)),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildModelSelectionPanel(theme),
                        const SizedBox(height: 24),
                        _buildVariablesPanel(theme),
                      ],
                    ),
                  const SizedBox(height: 48),
                  _ResultsSection(modelType: _modelType),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
      title: Text(
        'Simulador de colas',
        style: TextStyle(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      centerTitle: false,
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Parametros del modelo',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Seleccione el tipo de sistema de colas y defina los parámetros de entrada. Elija el modelo (M/M/1, M/M/s) y especifique la tasa de llegada (λ), tasa de servicio (μ) y número de servidores (s) según corresponda.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildModelSelectionPanel(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schema, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Tipo de Modelo',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildSegmentedButton('M/M/1', 'mm1', theme),
                const SizedBox(height: 4),
                _buildSegmentedButton('M/M/s', 'mms', theme),
                const SizedBox(height: 4),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Divider(color: theme.colorScheme.outlineVariant),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: _modelType == 'mm1' ? 'M/M/1: ' : _modelType == 'mms' ? 'M/M/s: ' : 'M/G/1: ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface),
                ),
                TextSpan(
                  text: _modelType == 'mm1' 
                    ? 'Llegada: Markoviana, servicio: Markoviano, 1 servidor. Capacidad de cola infinita.'
                    : _modelType == 'mms'
                    ? 'Llegada: Markoviana, servicio: Markoviano, s servidores. Capacidad de cola infinita.'
                    : 'Llegada: Markoviana, servicio: General, 1 servidor. Capacidad de cola infinita.',
                ),
              ],
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          )
        ],
      ),
    );
  }

  Widget _buildSegmentedButton(String label, String value, ThemeData theme) {
    bool isSelected = _modelType == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _modelType = value;
          if (_modelType == 'mm1') {
            _sController.text = '1';
          }
        });
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            )
          ] : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildVariablesPanel(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Variables',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),
            _buildInputRow(
              theme,
              label: 'Llegadas por minuto',
              sublabel: 'Promedio de llegadas por minuto',
              prefix: 'λ',
              controller: _lambdaController,
              isInteger: false,
            ),
            const SizedBox(height: 32),
            _buildInputRow(
              theme,
              label: 'Servicios por minuto',
              sublabel: 'Promedio de servicios por minuto',
              prefix: 'μ',
              controller: _muController,
              isInteger: false,
            ),
            const SizedBox(height: 32),
            Opacity(
              opacity: _modelType == 'mm1' ? 0.5 : 1.0,
              child: _buildInputRow(
                theme,
                label: 'Servidores',
                sublabel: 'Número de servidores',
                prefix: 's',
                controller: _sController,
                isInteger: true,
                enabled: _modelType != 'mm1',
              ),
            ),
            const SizedBox(height: 48),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _onCalculate,
                icon: const Icon(Icons.play_circle, color: Colors.white),
                label: const Text('Simular', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow(
    ThemeData theme, {
    required String label,
    required String sublabel,
    required String prefix,
    required TextEditingController controller,
    required bool isInteger,
    bool enabled = true,
  }) {
    final isDesktop = MediaQuery.of(context).size.width > 600;
    
    Widget labelWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          sublabel,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    Widget inputWidget = TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: GoogleFonts.jetBrainsMono(
        color: theme.colorScheme.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: enabled ? theme.colorScheme.surface : theme.colorScheme.surfaceContainerHighest,
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                prefix,
                style: TextStyle(fontSize: 18, color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 4),
              Text(
                '=',
                style: TextStyle(color: theme.colorScheme.outline),
              ),
            ],
          ),
        ),
        suffixIcon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: enabled ? () {
                final val = double.tryParse(controller.text) ?? 0;
                controller.text = (val + (isInteger ? 1 : 0.1)).toStringAsFixed(isInteger ? 0 : 1);
              } : null,
              child: const Icon(Icons.keyboard_arrow_up, size: 16),
            ),
            InkWell(
              onTap: enabled ? () {
                final val = double.tryParse(controller.text) ?? 0;
                if (val > 0) {
                  controller.text = (val - (isInteger ? 1 : 0.1)).toStringAsFixed(isInteger ? 0 : 1);
                }
              } : null,
              child: const Icon(Icons.keyboard_arrow_down, size: 16),
            ),
          ],
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 20),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Required';
        final n = num.tryParse(value);
        if (n == null) return 'Invalid value';
        if (n <= 0) return 'Must be > 0';
        if (isInteger && n is! int && int.tryParse(value) == null) return 'Must be integer';
        return null;
      },
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 1, child: labelWidget),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: inputWidget),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          labelWidget,
          const SizedBox(height: 8),
          inputWidget,
        ],
      );
    }
  }


}

class _ResultsSection extends StatelessWidget {
  final String modelType;
  const _ResultsSection({required this.modelType});

  @override
  Widget build(BuildContext context) {
    return Consumer<QueueProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              provider.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          );
        }

        if (provider.result == null) return const SizedBox.shrink();

        final res = provider.result!;
        final theme = Theme.of(context);

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Resultados:',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => PdfService.generateAndPrintPdf(res, modelType == 'mm1' ? 'M/M/1' : (modelType == 'mg1' ? 'M/G/1' : 'M/M/s')),
                    icon: const Icon(Icons.picture_as_pdf, size: 18),
                    label: const Text('Exportar PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      foregroundColor: theme.colorScheme.onSecondaryContainer,
                      elevation: 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = constraints.maxWidth > 600 ? 3 : 2;
                  double aspectRatio = constraints.maxWidth > 600 ? 2.5 : 2.0;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: aspectRatio,
                    children: [
                      _ResultCard(label: 'Utilización (ρ)', value: res.rho.toStringAsFixed(4)),
                      _ResultCard(label: 'Prob. Vacio (P₀)', value: res.p0.toStringAsFixed(4)),
                      _ResultCard(label: 'Longitud Cola (Lq)', value: res.lq.toStringAsFixed(4)),
                      _ResultCard(label: 'Longitud Sistema (Ls)', value: res.ls.toStringAsFixed(4)),
                      _ResultCard(label: 'Tiempo en Cola (Wq)', value: res.wq.toStringAsFixed(4)),
                      _ResultCard(label: 'Tiempo en Sistema (Ws)', value: res.ws.toStringAsFixed(4)),
                    ],
                  );
                }
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String label;
  final String value;

  const _ResultCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.jetBrainsMono(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
 