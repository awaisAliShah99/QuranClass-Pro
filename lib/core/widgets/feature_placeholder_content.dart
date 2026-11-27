import 'package:flutter/material.dart';

class FeaturePlaceholderContent extends StatelessWidget {
  const FeaturePlaceholderContent({
    required this.title,
    required this.description,
    required this.icon,
    this.additionalContent,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final Widget? additionalContent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 76,
                      height: 76,
                      child: Icon(icon, color: colorScheme.primary, size: 36),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
                if (additionalContent != null) ...[
                  const SizedBox(height: 32),
                  additionalContent!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
