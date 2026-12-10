import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../network/api.dart';

class ScreenBody extends StatelessWidget {
  const ScreenBody({
    super.key,
    required this.children,
    this.onRefresh,
    this.controller,
    this.padding = const EdgeInsets.fromLTRB(20, 14, 20, 28),
  });

  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final content = SingleChildScrollView(
      controller: controller,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
    return onRefresh == null
        ? content
        : RefreshIndicator(onRefresh: onRefresh!, child: content);
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.color = Palette.paper,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Ink(
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Palette.line.withValues(alpha: 0.72)),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x090F2518),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class LoadingBlock extends StatelessWidget {
  const LoadingBlock({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: CircularProgressIndicator(),
    ),
  );
}

class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.message,
    this.mark = 'INFO',
    this.onRetry,
  });

  factory StatusCard.error(Object error, VoidCallback retry) => StatusCard(
    message: errorMessage(error),
    mark: error is ApiFailure && error.isNetwork ? 'HORS LIGNE' : 'INFO',
    onRetry: retry,
  );

  final String message;
  final String mark;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          mark,
          style: const TextStyle(
            color: Palette.forest,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 7),
        Text(message),
        if (onRetry != null) ...[
          const SizedBox(height: 8),
          OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ],
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Palette.forest, Color(0xFF327350)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            '?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 23,
              height: 1,
            ),
          ),
        ),
      ),
      const SizedBox(width: 9),
      Flexible(
        child: Text(
          'ÇA DIT QUOI ?',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 0.3),
        ),
      ),
    ],
  );
}

class Artwork extends StatelessWidget {
  const Artwork({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.minimumHeight = 190,
  });

  final Widget child;
  final EdgeInsets padding;
  final double minimumHeight;

  static const asset = 'assets/images/abidjan-lagune.jpg';

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            excludeFromSemantics: true,
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xEF291912),
                  Color(0xAF301D1A),
                  Color(0x30401C19),
                ],
                stops: [0, 0.47, 1],
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: minimumHeight),
          child: Padding(padding: padding, child: child),
        ),
      ],
    ),
  );
}

String formatDay(BuildContext context, DateTime value) =>
    MaterialLocalizations.of(context).formatMediumDate(value.toUtc());
