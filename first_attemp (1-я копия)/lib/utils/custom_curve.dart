import 'package:flutter/material.dart';

class CubicCurve extends Curve {
  const CubicCurve();

  @override
  double transformInternal(double t) => t * t * t;
}


