import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../shared/widgets/motion.dart';

final _shownWrappedYearsProvider = Provider<Set<int>>((ref) => <int>{});

class WrappedWelcome extends ConsumerStatefulWidget {
  const WrappedWelcome({
    required this.year,
    required this.onOpen,
    required this.child,
    super.key,
  });

  final int? year;
  final ValueChanged<int> onOpen;
  final Widget child;

  @override
  ConsumerState<WrappedWelcome> createState() => _WrappedWelcomeState();
}

class _WrappedWelcomeState extends ConsumerState<WrappedWelcome> {
  int? _checkedYear;

  @override
  Widget build(BuildContext context) {
    final year = widget.year;
    if (year != null &&
        year != _checkedYear &&
        ModalRoute.isCurrentOf(context) == true) {
      _checkedYear = year;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.year == year) unawaited(_showWelcome(year));
      });
    }
    return widget.child;
  }

  Future<void> _showWelcome(int year) async {
    final shownYears = ref.read(_shownWrappedYearsProvider);
    if (shownYears.contains(year)) return;

    final store = ref.read(secureKeyValueStoreProvider);
    final key = 'wrapped_welcome_seen_$year';
    try {
      if (await store.read(key) == '1') {
        shownYears.add(year);
        return;
      }
    } catch (_) {
      // The in-memory record still prevents repeats during this session.
    }
    if (!mounted || widget.year != year) return;
    if (ModalRoute.isCurrentOf(context) != true) {
      _checkedYear = null;
      return;
    }
    if (!shownYears.add(year)) return;

    final open = showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x60000000),
      sheetAnimationStyle: reduceMotionOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => _WrappedWelcomeCard(year: year),
    );
    unawaited(store.write(key: key, value: '1').catchError((Object _) {}));
    if (await open == true && mounted && widget.year == year) {
      widget.onOpen(year);
    }
  }
}

class WrappedBanner extends StatelessWidget {
  const WrappedBanner({required this.year, required this.onTap, super.key});

  final int year;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: _WrappedArtwork(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 22,
                    color: Color(0xFFD8FFC7),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tu $year en BiciMAD',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WrappedWelcomeCard extends StatelessWidget {
  const _WrappedWelcomeCard({required this.year});

  final int year;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: SingleChildScrollView(
        child: Material(
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: _WrappedArtwork(
            child: Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 10, 12, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: IconButton.filled(
                        tooltip: 'Cerrar Wrapped',
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0x990E0921),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                    Text(
                      'Tu $year\nen BiciMAD',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        height: 1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD8FFC7),
                        foregroundColor: const Color(0xFF20143E),
                      ),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Ver mi Wrapped'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WrappedArtwork extends StatelessWidget {
  const _WrappedArtwork({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        const Positioned.fill(child: CustomPaint(painter: _WrappedPainter())),
        child,
      ],
    );
  }
}

class _WrappedPainter extends CustomPainter {
  const _WrappedPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFF181137), Color(0xFF5334A0)],
        ).createShader(bounds),
    );

    canvas.save();
    canvas.clipRect(bounds);
    canvas.translate(size.width * 0.88, size.height * 0.21);
    canvas.scale(size.shortestSide / 100);

    final ribbon = Path()
      ..moveTo(-44, -30)
      ..cubicTo(-27, -18, 19, -36, 29, -7)
      ..cubicTo(41, 28, -36, 34, -26, 60)
      ..cubicTo(-20, 75, 12, 66, 22, 96);
    canvas.drawPath(
      ribbon,
      Paint()
        ..color = const Color(0xFFB36BFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 19
        ..strokeCap = StrokeCap.round,
    );

    final fold = Path()
      ..moveTo(3, -17)
      ..lineTo(35, -13)
      ..lineTo(24, 23)
      ..quadraticBezierTo(10, 18, -6, 40)
      ..lineTo(-18, 24)
      ..quadraticBezierTo(1, 13, 3, -17)
      ..close();
    canvas.drawPath(fold, Paint()..color = const Color(0xFFFF775C));

    final ringPaint = Paint()
      ..color = const Color(0xFFD8FFC7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (final radius in [8.0, 15.0, 22.0]) {
      canvas.drawCircle(const Offset(-15, 5), radius, ringPaint);
    }
    canvas.restore();

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xF0171035)],
          stops: [0.20, 0.88],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(covariant _WrappedPainter oldDelegate) => false;
}
