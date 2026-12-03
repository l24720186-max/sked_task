import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Animación de entrada que cubre la pantalla principal mientras se cargan
/// los datos locales y luego se desvanece.
class SplashOverlay extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashOverlay({super.key, required this.onFinished});

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay> {
  bool _fadingOut = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _fadingOut = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedOpacity(
      opacity: _fadingOut ? 0 : 1,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      onEnd: () {
        if (_fadingOut) widget.onFinished();
      },
      child: Material(
        color: colorScheme.surface,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/logo/logo_glyph.png',
                      color: colorScheme.onPrimary,
                      filterQuality: FilterQuality.medium,
                    ),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.6, 0.6),
                    end: const Offset(1, 1),
                    duration: 650.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 400.ms)
                  .then(delay: 150.ms)
                  .shimmer(
                    duration: 900.ms,
                    color: colorScheme.onPrimary.withValues(alpha: 0.35),
                  ),
              const SizedBox(height: 22),
              Text(
                    'Sked & Task',
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onSurface,
                      letterSpacing: -0.5,
                    ),
                  )
                  .animate(delay: 250.ms)
                  .fadeIn(duration: 450.ms)
                  .slideY(begin: 0.4, end: 0, curve: Curves.easeOutCubic),
              const SizedBox(height: 6),
              Text(
                    'Tu semestre, en orden',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                  .animate(delay: 450.ms)
                  .fadeIn(duration: 450.ms)
                  .slideY(begin: 0.4, end: 0, curve: Curves.easeOutCubic),
            ],
          ),
        ),
      ),
    );
  }
}
