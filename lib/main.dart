import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const TangramStudioApp());
}

class TangramStudioApp extends StatelessWidget {
  const TangramStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wooden Tangram Studio',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF8A5A36),
        scaffoldBackgroundColor: const Color(0xFFF6F1E7),
      ),
      home: const TangramScreen(),
    );
  }
}

class _TangramPiece {
  final String name;
  final List<Offset> baseVertices; // Normalized around centroid (unit = 1.0)
  final Color woodColor;
  Offset position;
  double rotationDeg;
  bool flipped;

  _TangramPiece({
    required this.name,
    required this.baseVertices,
    required this.woodColor,
    required this.position,
    this.rotationDeg = 0,
    this.flipped = false,
  });
}

class TangramScreen extends StatefulWidget {
  const TangramScreen({super.key});

  @override
  State<TangramScreen> createState() => _TangramScreenState();
}

class _TangramScreenState extends State<TangramScreen> {
  static const List<String> _silhouettes = [
    'Classic Square',
    'Sitting Fox',
    'River Boat',
    'Graceful Swan',
  ];

  int _silhouetteIdx = 0;
  int _selectedPiece = 0;
  late List<_TangramPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _resetPieces();
  }

  void _resetPieces() {
    setState(() {
      _pieces = [
        _TangramPiece(
          name: 'Large Triangle A',
          baseVertices: const [
            Offset(-0.67, -0.33),
            Offset(0.33, -0.33),
            Offset(-0.67, 0.67),
          ],
          woodColor: const Color(0xFFC68B59),
          position: const Offset(95, 110),
          rotationDeg: 0,
        ),
        _TangramPiece(
          name: 'Large Triangle B',
          baseVertices: const [
            Offset(-0.67, -0.33),
            Offset(0.33, -0.33),
            Offset(-0.67, 0.67),
          ],
          woodColor: const Color(0xFF8C5332),
          position: const Offset(230, 110),
          rotationDeg: 90,
        ),
        _TangramPiece(
          name: 'Medium Triangle',
          baseVertices: const [
            Offset(-0.47, -0.24),
            Offset(0.24, -0.24),
            Offset(-0.47, 0.47),
          ],
          woodColor: const Color(0xFFD9A76A),
          position: const Offset(90, 320),
          rotationDeg: 45,
        ),
        _TangramPiece(
          name: 'Small Triangle A',
          baseVertices: const [
            Offset(-0.33, -0.17),
            Offset(0.17, -0.17),
            Offset(-0.33, 0.33),
          ],
          woodColor: const Color(0xFFA66E44),
          position: const Offset(175, 340),
          rotationDeg: 180,
        ),
        _TangramPiece(
          name: 'Small Triangle B',
          baseVertices: const [
            Offset(-0.33, -0.17),
            Offset(0.17, -0.17),
            Offset(-0.33, 0.33),
          ],
          woodColor: const Color(0xFF6E4226),
          position: const Offset(255, 340),
          rotationDeg: 270,
        ),
        _TangramPiece(
          name: 'Oak Square',
          baseVertices: const [
            Offset(-0.25, -0.25),
            Offset(0.25, -0.25),
            Offset(0.25, 0.25),
            Offset(-0.25, 0.25),
          ],
          woodColor: const Color(0xFFE0B882),
          position: const Offset(115, 225),
          rotationDeg: 45,
        ),
        _TangramPiece(
          name: 'Cedar Parallelogram',
          baseVertices: const [
            Offset(-0.50, -0.18),
            Offset(0.0, -0.18),
            Offset(0.50, 0.18),
            Offset(0.0, 0.18),
          ],
          woodColor: const Color(0xFFB56E45),
          position: const Offset(230, 225),
          rotationDeg: 0,
        ),
      ];
      _selectedPiece = 0;
    });
  }

  List<Offset> _transformedVertices(_TangramPiece p, double scale) {
    final rad = p.rotationDeg * (pi / 180);
    final cosA = cos(rad);
    final sinA = sin(rad);

    return p.baseVertices.map((v) {
      final vx = (p.flipped ? -v.dx : v.dx) * scale;
      final vy = v.dy * scale;
      final rx = vx * cosA - vy * sinA;
      final ry = vx * sinA + vy * cosA;
      return Offset(p.position.dx + rx, p.position.dy + ry);
    }).toList();
  }

  bool _pointInPolygon(Offset pt, List<Offset> poly) {
    bool inside = false;
    for (int i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      final xi = poly[i].dx, yi = poly[i].dy;
      final xj = poly[j].dx, yj = poly[j].dy;
      final intersect =
          ((yi > pt.dy) != (yj > pt.dy)) &&
          (pt.dx <
              (xj - xi) * (pt.dy - yi) / ((yj - yi) == 0 ? 0.0001 : (yj - yi)) +
                  xi);
      if (intersect) inside = !inside;
    }
    return inside;
  }

  @override
  Widget build(BuildContext context) {
    const double unitScale = 124.0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Wooden Tangram Studio',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF332316),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _resetPieces,
            icon: const Icon(Icons.refresh, color: Color(0xFF332316)),
            tooltip: 'Reset Wood Pieces',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_silhouettes.length, (idx) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(_silhouettes[idx]),
                      selected: _silhouetteIdx == idx,
                      onSelected: (_) => setState(() => _silhouetteIdx = idx),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    onPanStart: (d) {
                      // Select topmost piece under finger
                      for (int i = _pieces.length - 1; i >= 0; i--) {
                        final poly = _transformedVertices(
                          _pieces[i],
                          unitScale,
                        );
                        if (_pointInPolygon(d.localPosition, poly)) {
                          setState(() {
                            final picked = _pieces.removeAt(i);
                            _pieces.add(picked);
                            _selectedPiece = _pieces.length - 1;
                          });
                          break;
                        }
                      }
                    },
                    onPanUpdate: (d) {
                      setState(() {
                        final p = _pieces[_selectedPiece];
                        p.position = Offset(
                          (p.position.dx + d.delta.dx).clamp(
                            36.0,
                            constraints.maxWidth - 36.0,
                          ),
                          (p.position.dy + d.delta.dy).clamp(
                            36.0,
                            constraints.maxHeight - 36.0,
                          ),
                        );
                      });
                    },
                    onTapDown: (d) {
                      for (int i = _pieces.length - 1; i >= 0; i--) {
                        final poly = _transformedVertices(
                          _pieces[i],
                          unitScale,
                        );
                        if (_pointInPolygon(d.localPosition, poly)) {
                          setState(() {
                            final picked = _pieces.removeAt(i);
                            _pieces.add(picked);
                            _selectedPiece = _pieces.length - 1;
                          });
                          break;
                        }
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEBE2D3),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: const Color(0xFFD2C3AD),
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: CustomPaint(
                          painter: _TangramBoardPainter(
                            pieces: _pieces,
                            selectedIndex: _selectedPiece,
                            silhouetteIndex: _silhouetteIdx,
                            unitScale: unitScale,
                          ),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      setState(() {
                        _pieces[_selectedPiece].rotationDeg =
                            (_pieces[_selectedPiece].rotationDeg - 45) % 360;
                      });
                    },
                    icon: const Icon(Icons.rotate_left),
                    label: const Text('-45°'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      setState(() {
                        _pieces[_selectedPiece].rotationDeg =
                            (_pieces[_selectedPiece].rotationDeg + 45) % 360;
                      });
                    },
                    icon: const Icon(Icons.rotate_right),
                    label: const Text('+45°'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      setState(() {
                        _pieces[_selectedPiece].flipped =
                            !_pieces[_selectedPiece].flipped;
                      });
                    },
                    icon: const Icon(Icons.flip),
                    label: const Text('Flip'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Selected: ${_pieces[_selectedPiece].name} • Drag pieces onto the target silhouette',
              style: const TextStyle(fontSize: 11, color: Color(0xFF6B5B4B)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TangramBoardPainter extends CustomPainter {
  final List<_TangramPiece> pieces;
  final int selectedIndex;
  final int silhouetteIndex;
  final double unitScale;

  _TangramBoardPainter({
    required this.pieces,
    required this.selectedIndex,
    required this.silhouetteIndex,
    required this.unitScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.50;

    // Target recessed silhouette guide in center
    final silPath = Path();
    if (silhouetteIndex == 0) {
      // Classic Square
      silPath.addRect(
        Rect.fromCenter(center: Offset(cx, cy), width: 146, height: 146),
      );
    } else if (silhouetteIndex == 1) {
      // Sitting Fox silhouette
      silPath
        ..moveTo(cx - 35, cy - 85)
        ..lineTo(cx - 15, cy - 55)
        ..lineTo(cx + 10, cy - 85)
        ..lineTo(cx + 15, cy - 40)
        ..lineTo(cx - 10, cy - 15)
        ..lineTo(cx + 35, cy + 55)
        ..lineTo(cx + 75, cy + 35)
        ..lineTo(cx + 60, cy + 75)
        ..lineTo(cx - 45, cy + 75)
        ..lineTo(cx - 25, cy + 15)
        ..lineTo(cx - 50, cy - 35)
        ..close();
    } else if (silhouetteIndex == 2) {
      // River Sailboat silhouette
      silPath
        ..moveTo(cx, cy - 85)
        ..lineTo(cx + 55, cy + 20)
        ..lineTo(cx - 55, cy + 20)
        ..close()
        ..moveTo(cx - 80, cy + 30)
        ..lineTo(cx + 80, cy + 30)
        ..lineTo(cx + 50, cy + 72)
        ..lineTo(cx - 50, cy + 72)
        ..close();
    } else {
      // Graceful Swan silhouette
      silPath
        ..moveTo(cx - 35, cy - 88)
        ..lineTo(cx - 15, cy - 72)
        ..lineTo(cx - 22, cy - 12)
        ..lineTo(cx + 58, cy - 12)
        ..lineTo(cx + 78, cy + 25)
        ..lineTo(cx + 42, cy + 68)
        ..lineTo(cx - 45, cy + 68)
        ..lineTo(cx - 42, cy - 15)
        ..close();
    }

    canvas.drawPath(
      silPath,
      Paint()..color = const Color(0xFFD5C6B0).withValues(alpha: 0.65),
    );
    canvas.drawPath(
      silPath,
      Paint()
        ..color = const Color(0xFF9C8973)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Render each wooden tangram block
    for (int i = 0; i < pieces.length; i++) {
      final p = pieces[i];
      final rad = p.rotationDeg * (pi / 180);
      final cosA = cos(rad);
      final sinA = sin(rad);

      final path = Path();
      for (int vIdx = 0; vIdx < p.baseVertices.length; vIdx++) {
        final v = p.baseVertices[vIdx];
        final vx = (p.flipped ? -v.dx : v.dx) * unitScale;
        final vy = v.dy * unitScale;
        final rx = p.position.dx + (vx * cosA - vy * sinA);
        final ry = p.position.dy + (vx * sinA + vy * cosA);
        if (vIdx == 0) {
          path.moveTo(rx, ry);
        } else {
          path.lineTo(rx, ry);
        }
      }
      path.close();

      // Wood tile drop shadow
      canvas.drawPath(
        path.shift(const Offset(3, 5)),
        Paint()..color = Colors.black.withValues(alpha: 0.16),
      );

      // Wood fill
      canvas.drawPath(path, Paint()..color = p.woodColor);

      // Beveled wood edge outline
      final isSelected = i == selectedIndex;
      canvas.drawPath(
        path,
        Paint()
          ..color = isSelected
              ? const Color(0xFF2B1C10)
              : const Color(0xFF4A311E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 3.2 : 1.6
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TangramBoardPainter oldDelegate) => true;
}
