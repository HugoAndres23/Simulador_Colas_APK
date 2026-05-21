import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/queue_provider.dart';
import '../widgets/neumorphic_components.dart';
import 'results_page.dart';

class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _formKey = GlobalKey<FormState>();
  final _lambdaController = TextEditingController(text: '2.0');
  final _muController = TextEditingController(text: '3.0');
  final _sController = TextEditingController(text: '2');
  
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
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultsPage(
            modelType: _modelType,
            lambda: double.parse(_lambdaController.text),
            mu: double.parse(_muController.text),
            s: s,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF222222),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildModelSelection(),
                  const SizedBox(height: 24),
                  _buildVariablesPanel(),
                  const SizedBox(height: 32),
                  _buildSimulateButton(theme),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          'λμ',
          style: GoogleFonts.inter(
            color: const Color(0xFFFF8A00),
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 16),
        Container(
          width: 1,
          height: 32,
          color: Colors.white.withOpacity(0.2),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'erlang',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              'QUEUE SIMULATOR',
              style: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.4),
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModelSelection() {
    return NeumorphicOuter(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TIPO DE MODELO',
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildSegmentedButton('M/M/1', 'mm1')),
              const SizedBox(width: 16),
              Expanded(child: _buildSegmentedButton('M/M/s', 'mms')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedButton(String label, String value) {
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
      child: isSelected 
        ? Container(
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFF8A00),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF8A00).withOpacity(0.4),
                  offset: const Offset(0, 4),
                  blurRadius: 12,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          )
        : NeumorphicInner(
            height: 56,
            borderRadius: 16,
            padding: EdgeInsets.zero,
            child: Center(
              child: Text(
                label,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.4),
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildVariablesPanel() {
    return NeumorphicOuter(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'VARIABLES',
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          _buildCustomInputField(
            title: 'TASA DE LLEGADA',
            prefix: 'λ',
            controller: _lambdaController,
            isInteger: false,
            description: 'Clientes por unidad de tiempo',
          ),
          const SizedBox(height: 24),
          _buildCustomInputField(
            title: 'TASA DE SERVICIO',
            prefix: 'μ',
            controller: _muController,
            isInteger: false,
            description: 'Clientes atendidos por servidor',
          ),
          if (_modelType == 'mms') ...[
            const SizedBox(height: 24),
            _buildCustomInputField(
              title: 'SERVIDORES',
              prefix: 's',
              controller: _sController,
              isInteger: true,
              description: 'Número de servidores paralelos',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomInputField({
    required String title,
    required String prefix,
    required TextEditingController controller,
    required bool isInteger,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        NeumorphicInner(
          height: 80,
          borderRadius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Text(
                prefix,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Requerido';
                    final n = num.tryParse(value);
                    if (n == null) return 'Inválido';
                    if (n <= 0) return '> 0';
                    return null;
                  },
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      final val = double.tryParse(controller.text) ?? 0;
                      controller.text = (val + (isInteger ? 1 : 0.1)).toStringAsFixed(isInteger ? 0 : 1);
                    },
                    child: const Icon(Icons.keyboard_arrow_up, color: Color(0xFFFF8A00), size: 20),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      final val = double.tryParse(controller.text) ?? 0;
                      if (val > (isInteger ? 1 : 0.1)) {
                        controller.text = (val - (isInteger ? 1 : 0.1)).toStringAsFixed(isInteger ? 0 : 1);
                      }
                    },
                    child: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFFF8A00), size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.3),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSimulateButton(ThemeData theme) {
    return GestureDetector(
      onTap: _onCalculate,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFFFF8A00),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF8A00).withOpacity(0.3),
              offset: const Offset(0, 8),
              blurRadius: 16,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_arrow, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Text(
              'Simular',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

 