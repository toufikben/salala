import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

/// The share link as a QR code, painted rather than generated as a file.
///
/// `qr` produces a matrix of booleans — it has no Flutter dependency and writes
/// no PNG. Painting the matrix directly keeps the page offline (no file, no
/// cache, no permission) and keeps the code crisp at every density. A quiet
/// zone of four modules is part of the QR spec, so it is drawn here rather than
/// left to whatever padding the surrounding card happens to have.
class QrCodeView extends StatelessWidget {
  const QrCodeView({
    super.key,
    required this.data,
    this.size = 220,
    this.quietZone = 4,
  });

  final String data;
  final double size;

  /// Modules of white border around the symbol. Scanners need it; a code
  /// painted flush to the edge of a card fails on a phone whose camera sees the
  /// card's coloured background as part of the finder pattern.
  final int quietZone;

  @override
  Widget build(BuildContext context) {
    final code = QrCode.fromData(
      data: data,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final image = QrImage(code);
    final modules = image.moduleCount + quietZone * 2;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _QrPainter(image, quietZone, modules),
        size: Size.square(size),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.image, this.quietZone, this.modules);

  final QrImage image;
  final int quietZone;
  final int modules;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = Colors.white;
    final ink = Paint()..color = Colors.black;
    canvas.drawRect(Offset.zero & size, background);

    final side = size.width / modules;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (!image.isDark(row, col)) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            (col + quietZone) * side,
            (row + quietZone) * side,
            // A fraction over one module closes the hairline seams that
            // antialiasing leaves between adjacent dark cells.
            side + 0.5,
            side + 0.5,
          ),
          ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) =>
      old.image != image ||
      old.quietZone != quietZone ||
      old.modules != modules;
}
