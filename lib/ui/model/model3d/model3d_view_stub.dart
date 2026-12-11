import 'package:flutter/widgets.dart';

/// Not on the web: no 3D model (the 2D model shows).
bool webglSupported() => false;

class Model3DCanvas extends StatelessWidget {
  const Model3DCanvas({
    super.key,
    required this.look,
    required this.bounce,
    required this.reduceMotion,
    required this.aspectRatio,
    required this.fallback,
  });

  final String look;
  final Object? bounce;
  final bool reduceMotion;
  final double aspectRatio;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => fallback;
}
