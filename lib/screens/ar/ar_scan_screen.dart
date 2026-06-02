import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../routes/app_routes.dart';

class ArScanScreen extends StatefulWidget {
  const ArScanScreen({super.key});

  @override
  State<ArScanScreen> createState() => _ArScanScreenState();
}

class _ArScanScreenState extends State<ArScanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanLineCtrl;
  late Animation<double> _scanLineAnim;
  bool _scanned = false;

  final _mockResult = {
    'name': 'Panadol 500mg',
    'dosage': '500mg (1 Tablet)',
    'expiry': '2025-08-30',
    'warnings': [
      'Do not exceed recommended dose',
      'Keep out of reach of children',
      'Consult doctor if symptoms persist',
    ],
  };

  @override
  void initState() {
    super.initState();
    _scanLineCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _scanLineAnim = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _scanLineCtrl, curve: Curves.easeInOut));

    // Auto-simulate a scan after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _scanned = true);
    });
  }

  @override
  void dispose() {
    _scanLineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PillPingAppBar(title: 'AR Scan', showBack: true),
      body: Column(children: [
        // Camera viewfinder
        Expanded(
          flex: 5,
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1B2A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppColors.primary.withOpacity(0.6), width: 2),
            ),
            child: Stack(children: [
              // Scan frame
              Center(
                child: Container(
                  width: 260,
                  height: 160,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.primary, width: 2),
                  ),
                  child: _scanned
                      ? const Center(
                          child: Icon(Icons.check_circle,
                              color: AppColors.success, size: 48))
                      : Stack(children: [
                          // Corner decorations
                          ..._buildCorners(),
                          // Animated scan line
                          AnimatedBuilder(
                            animation: _scanLineAnim,
                            builder: (_, __) => Positioned(
                              top: 160 * _scanLineAnim.value,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      AppColors.primary,
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ]),
                ),
              ),

              // Instruction text
              if (!_scanned)
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Column(children: [
                    Text('Align medicine label',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    Text('دوا کا لیبل سیدھا کریں',
                        style: GoogleFonts.notoNastaliqUrdu(
                            fontSize: 13, color: Colors.white70)),
                    const SizedBox(height: 8),
                    const Icon(Icons.volume_up_outlined,
                        color: Colors.white70, size: 20),
                  ]),
                ),
            ]),
          ),
        ),

        // Scan results
        Expanded(
          flex: 6,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: _scanned
                ? _ScanResults(
                    result: _mockResult,
                    onAddToStock: () {
                      context.pop();
                      context.push(
                          '${AppRoutes.addMedicine}?fromAR=true');
                    },
                  )
                : _ScanningState(),
          ),
        ),
      ]),
    );
  }

  List<Widget> _buildCorners() {
    const size = 16.0;
    const thick = 2.5;
    final color = AppColors.primary;
    return [
      Positioned(top: 0, left: 0,
          child: _Corner(top: true, left: true, size: size, thick: thick, color: color)),
      Positioned(top: 0, right: 0,
          child: _Corner(top: true, left: false, size: size, thick: thick, color: color)),
      Positioned(bottom: 0, left: 0,
          child: _Corner(top: false, left: true, size: size, thick: thick, color: color)),
      Positioned(bottom: 0, right: 0,
          child: _Corner(top: false, left: false, size: size, thick: thick, color: color)),
    ];
  }
}

class _Corner extends StatelessWidget {
  final bool top, left;
  final double size, thick;
  final Color color;
  const _Corner(
      {required this.top,
      required this.left,
      required this.size,
      required this.thick,
      required this.color});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _CornerPainter(
              top: top, left: left, color: color, thick: thick),
        ),
      );
}

class _CornerPainter extends CustomPainter {
  final bool top, left;
  final Color color;
  final double thick;
  const _CornerPainter(
      {required this.top,
      required this.left,
      required this.color,
      required this.thick});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thick
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final x1 = left ? 0.0 : size.width;
    final y1 = top ? 0.0 : size.height;
    final x2 = left ? size.width : 0.0;
    final y2 = top ? size.height : 0.0;
    canvas.drawLine(Offset(x1, y1), Offset(x2, y1), paint);
    canvas.drawLine(Offset(x1, y1), Offset(x1, y2), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _ScanningState extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation(AppColors.primary)),
            const SizedBox(height: 16),
            Text('Scanning...',
                style: GoogleFonts.poppins(
                    fontSize: 16, color: AppColors.textSecondary)),
          ],
        ),
      );
}

class _ScanResults extends StatelessWidget {
  final Map<String, dynamic> result;
  final VoidCallback onAddToStock;

  const _ScanResults(
      {required this.result, required this.onAddToStock});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final warnings = result['warnings'] as List<String>;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.bgCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.divider : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Scan Results',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
          _ResultRow(label: 'Medicine Name', value: result['name']),
          _ResultRow(label: 'Dosage', value: result['dosage']),
          _ResultRow(label: 'Expiry Date', value: result['expiry']),
          const SizedBox(height: 10),
          Text('Warnings',
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          ...warnings.map((w) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AppColors.danger.withOpacity(0.2)),
              ),
              child: Text(w,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.danger)),
            ),
          )),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onAddToStock,
              child: const Text('Add to Stock'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label, value;
  const _ResultRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: AppColors.textSecondary)),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 15, fontWeight: FontWeight.w600)),
        ]),
      );
}
