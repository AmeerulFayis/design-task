import 'package:material_ui/material_ui.dart';

class PurchaseBreakupCard extends StatefulWidget {
  const PurchaseBreakupCard({super.key});

  @override
  State<PurchaseBreakupCard> createState() => _PurchaseBreakupCardState();
}

class _PurchaseBreakupCardState extends State<PurchaseBreakupCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int? _selectedColumnIndex;

  final List<YearData> _data = const [
    YearData(
      year: '2018',
      bottomVal: '1.2M',
      middleVal: '2.5M',
      topVal: '5.8M',
      bottomFactor: 0.17,
      middleFactor: 0.14,
      topFactor: 0.17,
    ),
    YearData(
      year: '2019',
      bottomVal: '2.8M',
      middleVal: '4.2M',
      topVal: '12.5M',
      bottomFactor: 0.26,
      middleFactor: 0.16,
      topFactor: 0.23,
    ),
    YearData(
      year: '2020',
      bottomVal: '4.5M',
      middleVal: '6.1M',
      topVal: '28.4M',
      bottomFactor: 0.32,
      middleFactor: 0.18,
      topFactor: 0.30,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F7),
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 30,
            offset: Offset(0, 15),
          ),
          BoxShadow(
            color: Colors.white,
            blurRadius: 20,
            offset: Offset(-5, -5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0xFFE9ECF0),
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Purchase breakup by year',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF212529),
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return AspectRatio(
                  aspectRatio: 1.05,
                  child: GestureDetector(
                    onTapDown: (details) {
                      _handleTap(details.localPosition);
                    },
                    child: CustomPaint(
                      painter: _IsometricChartPainter(
                        data: _data,
                        progress: _animation.value,
                        selectedIndex: _selectedColumnIndex,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleTap(Offset position) {
    // Determine which column was tapped for interactivity
    final width = context.size?.width ?? 300;
    const leftMargin = 55.0;
    const rightMargin = 15.0;
    final chartWidth = width - leftMargin - rightMargin;
    
    final col1X = leftMargin + chartWidth * 0.22;
    final col2X = leftMargin + chartWidth * 0.50;
    final col3X = leftMargin + chartWidth * 0.78;

    int? tapped;
    if ((position.dx - col1X).abs() < 40) {
      tapped = 0;
    } else if ((position.dx - col2X).abs() < 40) {
      tapped = 1;
    } else if ((position.dx - col3X).abs() < 40) {
      tapped = 2;
    }

    setState(() {
      _selectedColumnIndex = _selectedColumnIndex == tapped ? null : tapped;
    });
  }
}

class YearData {
  final String year;
  final String bottomVal;
  final String middleVal;
  final String topVal;
  final double bottomFactor;
  final double middleFactor;
  final double topFactor;

  const YearData({
    required this.year,
    required this.bottomVal,
    required this.middleVal,
    required this.topVal,
    required this.bottomFactor,
    required this.middleFactor,
    required this.topFactor,
  });
}

class _IsometricChartPainter extends CustomPainter {
  final List<YearData> data;
  final double progress;
  final int? selectedIndex;

  _IsometricChartPainter({
    required this.data,
    required this.progress,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftMargin = 55.0;
    const rightMargin = 15.0;
    const topMargin = 25.0;
    const bottomMargin = 45.0;

    final chartWidth = size.width - leftMargin - rightMargin;
    final chartHeight = size.height - topMargin - bottomMargin;

    final yLevels = ['50M', '10M', '5M', '1M', '1L'];
    final levelYPositions = <double>[];

    // 1. Draw Dashed Gridlines and Y-Axis Labels
    final linePaint = Paint()
      ..color = const Color(0xFFE5E8EE)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final textStyle = const TextStyle(
      color: Color(0xFF212529),
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    for (int i = 0; i < yLevels.length; i++) {
      final y = topMargin + (chartHeight / (yLevels.length - 1)) * i;
      levelYPositions.add(y);

      // Draw Label
      final tp = TextPainter(
        text: TextSpan(text: yLevels[i], style: textStyle),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(leftMargin - tp.width - 14, y - tp.height / 2));

      // Draw Dashed Line across chart
      _drawDashedLine(
        canvas,
        Offset(leftMargin, y),
        Offset(size.width - rightMargin, y),
        linePaint,
        dashWidth: 4,
        dashSpace: 4,
      );
    }

    final baseY = levelYPositions.last;

    // 2. Draw Ground Ellipse Platform Shadow
    final groundCenter = Offset(leftMargin + chartWidth * 0.5, baseY + 6);
    final groundRect = Rect.fromCenter(
      center: groundCenter,
      width: chartWidth * 0.88,
      height: 34.0,
    );

    final groundPaint = Paint()
      ..color = const Color(0xFFE2E5EC)
      ..style = PaintingStyle.fill;

    canvas.drawOval(groundRect, groundPaint);

    // 3. Columns X positions
    final colXPositions = [
      leftMargin + chartWidth * 0.22,
      leftMargin + chartWidth * 0.50,
      leftMargin + chartWidth * 0.78,
    ];

    final blockWidth = (chartWidth * 0.125).clamp(36.0, 52.0);
    final blockDepth = blockWidth * 0.38;

    // Colors palette
    // Top Block: Cyan / Ice Sky Blue
    const topBlockColors = _BlockColors(
      top: Color(0xFFD6F2FE),
      left: Color(0xFF86CEF0),
      right: Color(0xFFBBE5FA),
    );

    // Middle Block: Purple / Violet
    const middleBlockColors = _BlockColors(
      top: Color(0xFFC27DEB),
      left: Color(0xFF8433BA),
      right: Color(0xFFA149DA),
    );

    // Bottom Block: Indigo / Royal Blue
    const bottomBlockColors = _BlockColors(
      top: Color(0xFF8E9EF4),
      left: Color(0xFF565EC5),
      right: Color(0xFF6E7ADF),
    );

    // 4. Draw Columns
    for (int col = 0; col < data.length; col++) {
      final cx = colXPositions[col];
      final item = data[col];

      final isSelected = selectedIndex == col;

      final bHeight = chartHeight * item.bottomFactor * progress;
      final mHeight = chartHeight * item.middleFactor * progress;
      final tHeight = chartHeight * item.topFactor * progress;

      const gap = 8.0;

      // Bottom Block
      final bBaseY = baseY - 2;
      _draw3DCuboid(
        canvas: canvas,
        cx: cx,
        cy: bBaseY,
        w: blockWidth,
        hTop: blockDepth,
        h: bHeight,
        colors: isSelected ? _highlightColors(bottomBlockColors) : bottomBlockColors,
      );

      // Middle Block
      final mBaseY = bBaseY - bHeight - blockDepth - gap;
      _draw3DCuboid(
        canvas: canvas,
        cx: cx,
        cy: mBaseY,
        w: blockWidth,
        hTop: blockDepth,
        h: mHeight,
        colors: isSelected ? _highlightColors(middleBlockColors) : middleBlockColors,
      );

      // Top Block
      final tBaseY = mBaseY - mHeight - blockDepth - gap;
      _draw3DCuboid(
        canvas: canvas,
        cx: cx,
        cy: tBaseY,
        w: blockWidth,
        hTop: blockDepth,
        h: tHeight,
        colors: isSelected ? _highlightColors(topBlockColors) : topBlockColors,
      );

      // 5. Draw Year Label under column
      final yearStyle = TextStyle(
        color: const Color(0xFF212529),
        fontSize: 17,
        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
      );
      final yearPainter = TextPainter(
        text: TextSpan(text: item.year, style: yearStyle),
        textDirection: TextDirection.ltr,
      );
      yearPainter.layout();
      yearPainter.paint(
        canvas,
        Offset(cx - yearPainter.width / 2, baseY + 26),
      );
    }
  }

  void _draw3DCuboid({
    required Canvas canvas,
    required double cx,
    required double cy,
    required double w,
    required double hTop,
    required double h,
    required _BlockColors colors,
  }) {
    if (h <= 0.5) return;

    final halfW = w / 2;

    // Top face vertices (Rhombus)
    final pFrontTop = Offset(cx, cy - h);
    final pRightTop = Offset(cx + halfW, cy - h - hTop);
    final pBackTop = Offset(cx, cy - h - 2 * hTop);
    final pLeftTop = Offset(cx - halfW, cy - h - hTop);

    // Bottom vertices
    final pFrontBot = Offset(cx, cy);
    final pRightBot = Offset(cx + halfW, cy - hTop);
    final pLeftBot = Offset(cx - halfW, cy - hTop);

    final paintLeft = Paint()..color = colors.left..style = PaintingStyle.fill;
    final paintRight = Paint()..color = colors.right..style = PaintingStyle.fill;
    final paintTop = Paint()..color = colors.top..style = PaintingStyle.fill;

    // 1. Draw Left Face
    final pathLeft = Path()
      ..moveTo(pLeftTop.dx, pLeftTop.dy)
      ..lineTo(pFrontTop.dx, pFrontTop.dy)
      ..lineTo(pFrontBot.dx, pFrontBot.dy)
      ..lineTo(pLeftBot.dx, pLeftBot.dy)
      ..close();
    canvas.drawPath(pathLeft, paintLeft);

    // 2. Draw Right Face
    final pathRight = Path()
      ..moveTo(pFrontTop.dx, pFrontTop.dy)
      ..lineTo(pRightTop.dx, pRightTop.dy)
      ..lineTo(pRightBot.dx, pRightBot.dy)
      ..lineTo(pFrontBot.dx, pFrontBot.dy)
      ..close();
    canvas.drawPath(pathRight, paintRight);

    // 3. Draw Top Face
    final pathTop = Path()
      ..moveTo(pFrontTop.dx, pFrontTop.dy)
      ..lineTo(pRightTop.dx, pRightTop.dy)
      ..lineTo(pBackTop.dx, pBackTop.dy)
      ..lineTo(pLeftTop.dx, pLeftTop.dy)
      ..close();
    canvas.drawPath(pathTop, paintTop);

    // Subtle edge highlight outline for crisp 3D definition
    final strokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    canvas.drawPath(pathLeft, strokePaint);
    canvas.drawPath(pathRight, strokePaint);
    canvas.drawPath(pathTop, strokePaint);
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint, {
    required double dashWidth,
    required double dashSpace,
  }) {
    double dx = p2.dx - p1.dx;
    double count = dx / (dashWidth + dashSpace);
    for (int i = 0; i < count; i++) {
      double startX = p1.dx + i * (dashWidth + dashSpace);
      double endX = startX + dashWidth;
      if (endX > p2.dx) endX = p2.dx;
      canvas.drawLine(Offset(startX, p1.dy), Offset(endX, p1.dy), paint);
    }
  }

  _BlockColors _highlightColors(_BlockColors base) {
    return _BlockColors(
      top: Color.alphaBlend(Colors.white.withValues(alpha: 0.25), base.top),
      left: Color.alphaBlend(Colors.white.withValues(alpha: 0.15), base.left),
      right: Color.alphaBlend(Colors.white.withValues(alpha: 0.2), base.right),
    );
  }

  @override
  bool shouldRepaint(covariant _IsometricChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

class _BlockColors {
  final Color top;
  final Color left;
  final Color right;

  const _BlockColors({
    required this.top,
    required this.left,
    required this.right,
  });
}
