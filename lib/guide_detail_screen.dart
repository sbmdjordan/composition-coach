import 'package:flutter/material.dart';
import 'guide.dart';

class GuideDetailScreen extends StatelessWidget {
  final Guide guide;
  const GuideDetailScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    final tier = guide.tier;
    final tierColor = tier == 1
        ? Colors.green
        : tier == 2
            ? Colors.blue
            : Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: Text(guide.name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Chip(
              label: Text('Tier $tier',
                  style: TextStyle(
                      color: tierColor, fontWeight: FontWeight.w600, fontSize: 12)),
              backgroundColor: tierColor.withValues(alpha: 0.12),
              side: BorderSide(color: tierColor.withValues(alpha: 0.4)),
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          _Section('What it is', guide.whatItIs),
          _Section('How to spot it', guide.howToSpot),
          _Section('How to create it', guide.howToCreate),
          _Section('Common mistake', guide.commonMistake,
              accent: Colors.orange.shade700),
          _ExamplesSection(guide),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  final Color? accent;
  const _Section(this.title, this.body, {this.accent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: accent ?? Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  )),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ExamplesSection extends StatelessWidget {
  final Guide guide;
  const _ExamplesSection(this.guide);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Examples',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                )),
        const SizedBox(height: 12),
        ...guide.examples.asMap().entries.map((e) {
          final assetPath = 'assets/examples/${guide.id}_${e.key + 1}.jpg';
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    assetPath,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 140,
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: Icon(Icons.image_not_supported_outlined,
                          color: scheme.outline),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(top: 1, right: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Text('${e.key + 1}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer)),
                    ),
                    Expanded(
                      child: Text(e.value,
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
