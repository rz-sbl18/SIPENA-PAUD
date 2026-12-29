import 'package:flutter/material.dart';
import '../theme/sipena_theme.dart';

class LedgerCard extends StatelessWidget {
  const LedgerCard({
    super.key,
    required this.child,
    this.headerTitle,
    this.headerAction,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final String? headerTitle;
  final Widget? headerAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SipenaColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SipenaColors.border),
        boxShadow: SipenaColors.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (headerTitle != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: const BoxDecoration(
                  color: SipenaColors.bg,
                  border: Border(bottom: BorderSide(color: SipenaColors.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        headerTitle!,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: SipenaColors.muted,
                        ),
                      ),
                    ),
                    if (headerAction != null) ...[
                      const SizedBox(width: 8),
                      headerAction!,
                    ],
                  ],
                ),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.isWarning = false,
    this.isNeutral = false,
  });

  final String label;
  final bool isWarning;
  final bool isNeutral;

  @override
  Widget build(BuildContext context) {
    final bgColor = isWarning
        ? SipenaColors.warningBg
        : isNeutral
            ? SipenaColors.primaryLight
            : SipenaColors.successBg;
    final textColor = isWarning
        ? SipenaColors.warning
        : isNeutral
            ? SipenaColors.primary
            : SipenaColors.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class SummaryMetric {
  const SummaryMetric({
    required this.label,
    required this.value,
    required this.caption,
    this.valueColor = SipenaColors.text,
  });

  final String label;
  final String value;
  final String caption;
  final Color valueColor;
}

class LedgerSummaryStrip extends StatelessWidget {
  const LedgerSummaryStrip({
    super.key,
    required this.focalLabel,
    required this.focalValue,
    required this.focalCaption,
    required this.metrics,
  });

  final String focalLabel;
  final String focalValue;
  final String focalCaption;
  final List<SummaryMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 820;
        final focalBlock = Container(
          width: isCompact ? double.infinity : 280,
          decoration: const BoxDecoration(
            gradient: SipenaColors.botanicalGradient,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                focalLabel,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                  color: Color(0xFFD5E5E0),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                focalValue,
                style: SipenaTheme.headingStyle(
                  24,
                  color: SipenaColors.surface,
                ).copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                focalCaption,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFFC2D1CA),
                ),
              ),
            ],
          ),
        );

        final metricTiles = [
          for (var i = 0; i < metrics.length; i++)
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  border: i < metrics.length - 1
                      ? const Border(
                          right: BorderSide(color: SipenaColors.border),
                        )
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      metrics[i].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: SipenaColors.muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        metrics[i].value,
                        style: SipenaTheme.tabularStyle(
                          size: 19,
                          color: metrics[i].valueColor,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metrics[i].caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: SipenaColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ];

        return Container(
          decoration: BoxDecoration(
            color: SipenaColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SipenaColors.border),
            boxShadow: SipenaColors.softShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    focalBlock,
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: metricTiles,
                      ),
                    ),
                  ],
                )
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [focalBlock, ...metricTiles],
                  ),
                ),
        );
      },
    );
  }
}
