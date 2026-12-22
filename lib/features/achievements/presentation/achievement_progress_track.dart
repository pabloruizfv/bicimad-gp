import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../domain/achievement.dart';
import 'achievement_badge_assets.dart';

class AchievementProgressTrack extends StatelessWidget {
  const AchievementProgressTrack({required this.progress, super.key});

  final AchievementProgress progress;

  @override
  Widget build(BuildContext context) {
    final levels = progress.definition.levels;
    final theme = Theme.of(context);
    const markerSize = 34.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final travelWidth = constraints.maxWidth - markerSize;
        return SizedBox(
          key: const ValueKey('achievement-progress-track'),
          height: 54,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: markerSize / 2,
                right: markerSize / 2,
                top: markerSize / 2 - 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    stopIndicatorRadius: 0,
                    value: _milestoneProgress(
                      progress.progress,
                      levels,
                      trackWidth: travelWidth,
                      markerClearance: markerSize / 2 + 3,
                    ),
                    backgroundColor: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.45),
                  ),
                ),
              ),
              for (var index = 0; index < levels.length; index++)
                Positioned(
                  left: levels.length == 1
                      ? travelWidth / 2
                      : travelWidth * index / (levels.length - 1),
                  top: 0,
                  child: SizedBox(
                    width: markerSize,
                    child: Column(
                      children: [
                        SvgPicture.asset(
                          baseAchievementBadgeAssetPath(levels[index].id),
                          key: ValueKey(
                            'achievement-level-marker-${levels[index].id.name}',
                          ),
                          width: markerSize,
                          height: markerSize,
                        ),
                        Text(
                          '${levels[index].threshold}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.58),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

double _milestoneProgress(
  int progress,
  List<AchievementLevelDefinition> levels, {
  required double trackWidth,
  required double markerClearance,
}) {
  if (trackWidth <= 0 || levels.isEmpty || progress < levels.first.threshold) {
    return 0;
  }
  if (levels.length == 1 || progress >= levels.last.threshold) {
    return 1;
  }
  final segmentCount = levels.length - 1;
  final segmentWidth = trackWidth / segmentCount;
  // Leave the next medal's space clear while its threshold is still pending.
  // Once reached, the next segment starts at that medal's center.
  final usableFraction = (1 - markerClearance / segmentWidth).clamp(0.0, 1.0);
  for (var index = 0; index < segmentCount; index++) {
    final current = levels[index];
    final next = levels[index + 1];
    if (progress < next.threshold) {
      final segmentProgress =
          (progress - current.threshold) / (next.threshold - current.threshold);
      return (index + segmentProgress * usableFraction) / segmentCount;
    }
  }
  return 1;
}
