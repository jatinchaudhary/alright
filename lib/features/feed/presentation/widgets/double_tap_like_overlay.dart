import 'package:flutter/material.dart';
import 'heart_animation_widget.dart';

/// Transparent gesture layer that spawns spring-animated hearts on double-tap.
///
/// Supports rapid multi-tap — each tap spawns its own independent heart widget
/// with a unique key. Hearts auto-remove after their animation completes.
class DoubleTapLikeOverlay extends StatefulWidget {
  const DoubleTapLikeOverlay({
    super.key,
    required this.onDoubleTap,
    required this.child,
  });

  final VoidCallback onDoubleTap;
  final Widget child;

  @override
  State<DoubleTapLikeOverlay> createState() => _DoubleTapLikeOverlayState();
}

class _DoubleTapLikeOverlayState extends State<DoubleTapLikeOverlay> {
  final List<_HeartEntry> _hearts = [];
  int _nextId = 0;
  Offset? _pendingTapPosition;

  void _onDoubleTapDown(TapDownDetails details) {
    _pendingTapPosition = details.localPosition;
  }

  void _onDoubleTap() {
    final pos = _pendingTapPosition;
    if (pos == null) return;

    final id = _nextId++;
    setState(() {
      _hearts.add(_HeartEntry(id: id, position: pos));
    });
    widget.onDoubleTap();
  }

  void _removeHeart(int id) {
    setState(() {
      _hearts.removeWhere((h) => h.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onDoubleTapDown: _onDoubleTapDown,
      onDoubleTap: _onDoubleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          // Hearts rendered above all content but ignore pointer
          for (final heart in _hearts)
            HeartAnimationWidget(
              key: ValueKey(heart.id),
              position: heart.position,
              onComplete: () => _removeHeart(heart.id),
            ),
        ],
      ),
    );
  }
}

class _HeartEntry {
  const _HeartEntry({required this.id, required this.position});
  final int id;
  final Offset position;
}
