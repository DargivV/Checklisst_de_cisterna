import 'package:flutter/material.dart';

class PageCategoryWidget extends StatelessWidget {
  final String title;
  final Map<String, bool> datasource;
  final bool incluirObservaciones;
  final List<Widget> observacionesList;
  final Function(String, bool) onCheckChanged;

  const PageCategoryWidget({
    super.key,
    required this.title,
    required this.datasource,
    required this.onCheckChanged,
    this.incluirObservaciones = false,
    this.observacionesList = const [],
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 80),
      child: CustomPaint(

        painter: NotebookPainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // titel de categoria
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade900,
                  ),
                ),
              ),


              ...datasource.keys.map((key) {
                return CheckboxListTile(
                  title: Text(key, style: const TextStyle(fontSize: 14)),
                  value: datasource[key],
                  dense: true,
                  onChanged: (val) {
                    if (val != null) {
                      onCheckChanged(key, val);
                    }
                  },
                );
              }).toList(),


              if (incluirObservaciones) ...[
                const SizedBox(height: 20),
                Text(
                  'OBSERVACIONES GENERALES',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade900,
                  ),
                ),
                const SizedBox(height: 10),
                ...observacionesList,
              ]
            ],
          ),
        ),
      ),
    );
  }
}

class NotebookPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.15)
      ..strokeWidth = 1.0;
    const double lineSpacing = 32.0;

    for (double y = lineSpacing; y < size.height; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final marginPaint = Paint()
      ..color = Colors.red.withOpacity(0.25)
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(35, 0), Offset(35, size.height), marginPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}