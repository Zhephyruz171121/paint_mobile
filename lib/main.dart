import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Paint Mobile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PaintScreen(),
    );
  }
}

class PaintScreen extends StatefulWidget {
  const PaintScreen({super.key});

  @override
  State<PaintScreen> createState() => _PaintScreenState();
}

class _PaintScreenState extends State<PaintScreen> {
  List<DrawingPoint> drawingPoints = [];
  Color selectedColor = Colors.black;
  double strokeWidth = 3.0;
  bool isEraser = false;

  // Colores disponibles
  final List<Color> colors = [
    Colors.black,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.brown,
    Colors.grey,
  ];

  void undoLastStroke() {
    if (drawingPoints.isEmpty) return;

    setState(() {
      // Remover el último punto null si existe
      if (drawingPoints.last.offset == null) {
        drawingPoints.removeLast();
      }

      // Remover puntos hasta encontrar el siguiente punto null (o vaciar la lista)
      while (drawingPoints.isNotEmpty && drawingPoints.last.offset != null) {
        drawingPoints.removeLast();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paint Mobile'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: 'Deshacer',
            onPressed: drawingPoints.isEmpty ? null : undoLastStroke,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Borrar todo',
            onPressed: () {
              setState(() {
                drawingPoints.clear();
              });
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Canvas de dibujo (fondo)
          Positioned.fill(
            child: GestureDetector(
              onPanStart: (details) {
                setState(() {
                  drawingPoints.add(
                    DrawingPoint(
                      offset: details.localPosition,
                      paint: Paint()
                        ..color = isEraser ? Colors.white : selectedColor
                        ..strokeWidth = strokeWidth
                        ..strokeCap = StrokeCap.round
                        ..isAntiAlias = true,
                    ),
                  );
                });
              },
              onPanUpdate: (details) {
                setState(() {
                  drawingPoints.add(
                    DrawingPoint(
                      offset: details.localPosition,
                      paint: Paint()
                        ..color = isEraser ? Colors.white : selectedColor
                        ..strokeWidth = strokeWidth
                        ..strokeCap = StrokeCap.round
                        ..isAntiAlias = true,
                    ),
                  );
                });
              },
              onPanEnd: (details) {
                setState(() {
                  drawingPoints.add(DrawingPoint(offset: null, paint: null));
                });
              },
              child: Container(
                color: Colors.white,
                child: CustomPaint(
                  painter: DrawingPainter(drawingPoints: drawingPoints),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          // Barra de herramientas (arriba)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withAlpha(76),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Selector de colores
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: colors.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedColor = colors[index];
                              isEraser = false;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors[index],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    selectedColor == colors[index] && !isEraser
                                    ? Colors.blue
                                    : Colors.grey,
                                width:
                                    selectedColor == colors[index] && !isEraser
                                    ? 3
                                    : 1,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Controles de grosor y borrador
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Borrador
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            isEraser = !isEraser;
                          });
                        },
                        icon: Icon(
                          Icons.cleaning_services,
                          color: isEraser ? Colors.white : Colors.black,
                        ),
                        label: Text(
                          'Borrador',
                          style: TextStyle(
                            color: isEraser ? Colors.white : Colors.black,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isEraser
                              ? Colors.blue
                              : Colors.grey[200],
                        ),
                      ),
                      // Control de grosor
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              'Grosor: ${strokeWidth.toInt()}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Slider(
                              min: 1,
                              max: 20,
                              value: strokeWidth,
                              onChanged: (value) {
                                setState(() {
                                  strokeWidth = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Clase para representar un punto de dibujo
class DrawingPoint {
  final Offset? offset;
  final Paint? paint;

  DrawingPoint({this.offset, this.paint});
}

// Painter personalizado para dibujar en el canvas
class DrawingPainter extends CustomPainter {
  final List<DrawingPoint> drawingPoints;

  DrawingPainter({required this.drawingPoints});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < drawingPoints.length - 1; i++) {
      if (drawingPoints[i].offset != null &&
          drawingPoints[i + 1].offset != null) {
        canvas.drawLine(
          drawingPoints[i].offset!,
          drawingPoints[i + 1].offset!,
          drawingPoints[i].paint!,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
