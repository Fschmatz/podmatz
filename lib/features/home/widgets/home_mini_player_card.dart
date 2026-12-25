import 'package:podmatz/podmatz.dart';
import 'package:flutter/material.dart';
import 'package:material_shapes/material_shapes.dart';

class HomeMiniPlayerCard extends StatelessWidget {
  const HomeMiniPlayerCard({
    super.key,
    required this.channel,
    required this.title,
    required this.position,
    required this.timeLeft,
    this.totalTime,
    this.playing = false,
    this.onPlayPause,
  });

  final String channel;
  final String title;
  final Duration position;
  final Duration timeLeft;
  final Duration? totalTime;
  final bool playing;
  final VoidCallback? onPlayPause;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final String posStr = position.minutesLabel;
    final bool hasTotal = totalTime != null && totalTime!.inSeconds > 0;
    final String totalStr = hasTotal ? totalTime!.minutesLabel : '--:--';
    final bool isCompleted = hasTotal && position > Duration.zero && timeLeft.inSeconds <= 5;
    final bool showRemaining = hasTotal && !isCompleted && timeLeft.inSeconds > 0;
    final String remainingStr = timeLeft.remainingLabel;
    final Color backgroundColor = cs.onTertiaryContainer;
    final Color foregroundColor = cs.tertiaryContainer;
    final double textOpacity = 0.6;
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppValues.specialBorderRadius)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 12, bottomInset > 0 ? bottomInset + 10 : 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (channel.isNotEmpty && channel.toUpperCase() != 'PODCAST LOCAL') ...[
                    Text(
                      channel.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelSmall?.copyWith(
                        color: foregroundColor.withValues(alpha: textOpacity),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    2.gap,
                  ],
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleMedium?.copyWith(color: foregroundColor, fontWeight: FontWeight.w700),
                  ),
                  4.gap,
                  Row(
                    children: [
                      Text(
                        '$posStr / $totalStr',
                        style: tt.bodySmall?.copyWith(
                          color: foregroundColor.withValues(alpha: textOpacity),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (showRemaining)
                        Text(
                          '  •  Faltam $remainingStr',
                          style: tt.bodySmall?.copyWith(
                            color: foregroundColor.withValues(alpha: textOpacity),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            12.gap,
            Material(
              color: cs.tertiaryContainer,
              shape: MaterialShapeBorder(shape: ShapeValues.heroButtonShape),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPlayPause,
                child: SizedBox(
                  width: 65,
                  height: 65,
                  child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: cs.onTertiaryContainer, size: playing ? 30 : 32),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
