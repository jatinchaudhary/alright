import 'package:flutter/physics.dart';
import 'package:flutter/animation.dart';

/// Physically-modelled spring curves for premium motion.
///
/// Each curve simulates a real spring from rest (0) to target (1).
/// Tune stiffness/damping to control overshoot and settle speed.
abstract final class SpringCurves {
  static const Curve snappy = _SpringCurve(300, 22, 1);
  static const Curve bouncy = _SpringCurve(200, 15, 1);
  static const Curve gentle = _SpringCurve(150, 20, 1);
  static const Curve overshoot = _SpringCurve(380, 17, 1);
}

class _SpringCurve extends Curve {
  const _SpringCurve(this.stiffness, this.damping, this.mass);

  final double stiffness;
  final double damping;
  final double mass;

  @override
  double transformInternal(double t) {
    final sim = SpringSimulation(
      SpringDescription(mass: mass, stiffness: stiffness, damping: damping),
      0, // start
      1, // end
      0, // initial velocity
    );
    return sim.x(t);
  }
}
