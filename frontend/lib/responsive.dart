import 'package:flutter/widgets.dart';

/// Puntos de quiebre simples para adaptar la UI entre móvil, tablet y web/escritorio.
class Breakpoints {
  Breakpoints._();

  static const tablet = 700.0;
  static const desktop = 1100.0;
}

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= Breakpoints.tablet;

/// Número de columnas de la grilla de productos según el ancho disponible.
int gridColumns(double width) {
  if (width >= 1300) return 5;
  if (width >= 1000) return 4;
  if (width >= Breakpoints.tablet) return 3;
  return 2;
}

/// Centra el contenido y limita su ancho en pantallas grandes (web/escritorio),
/// evitando que las listas y grillas se estiren de forma incómoda.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 1200,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
