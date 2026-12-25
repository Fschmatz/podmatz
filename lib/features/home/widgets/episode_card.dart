import 'package:podmatz/podmatz.dart';
import 'package:flutter/material.dart';

class EpisodeCard extends StatelessWidget {
  const EpisodeCard({
    super.key,
    required this.episode,
    required this.playing,
    required this.onTap,
    this.onLongPress,
    required this.isGroupFoldersView,
  });

  final Episode episode;
  final bool playing;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isGroupFoldersView;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final audioState = locator<AudioPlayerCubit>().state;
    final bool showCover = audioState.showEpisodeCover;
    final bool isCompact = audioState.compactCards;
    final BorderRadius effectiveRadius = BorderRadius.circular(AppValues.defaultBorderRadius);
    final Color backgroundColor = playing
        ? cs.primaryContainer.withValues(alpha: 0.5)
        : isGroupFoldersView
        ? cs.surfaceContainer
        : cs.surfaceContainerHigh;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: backgroundColor, borderRadius: effectiveRadius),
      child: Stack(
        children: [
          _content(context, cs, showCover, isCompact),

          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap, onLongPress: onLongPress),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, ColorScheme cs, bool showCover, bool isCompact) {
    final TextTheme tt = Theme.of(context).textTheme;
    final int titleMaxLines = isCompact ? 1 : 2;
    final TextStyle? titleStyle = isCompact ? tt.titleSmall : tt.titleMedium;
    final double coverSize = isCompact ? AppValues.coverSizeCompact : AppValues.coverSize;
    final EdgeInsetsGeometry textPadding = EdgeInsets.fromLTRB(showCover ? 12 : 16, showCover ? 12 : 16, 16, showCover ? 12 : 16);
    final Color subtitleColor = playing ? cs.onPrimaryContainer.withValues(alpha: 0.6) : cs.onSurfaceVariant;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: showCover ? coverSize : 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showCover)
              SizedBox(
                width: coverSize,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _Cover(episode: episode),
                      if (playing)
                        Container(
                          color: Colors.black.withValues(alpha: 0.7),
                          child: Center(child: Icon(Icons.play_arrow_rounded, color: cs.onPrimaryContainer, size: 60)),
                        ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: textPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      episode.title,
                      style: titleStyle?.copyWith(color: playing ? cs.onPrimaryContainer : cs.onSurface, fontWeight: FontWeight.w700),
                      maxLines: titleMaxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    _EpisodeTimeInfo(episode: episode, playing: playing, subtitleColor: subtitleColor),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EpisodeTimeInfo extends StatelessWidget {
  const _EpisodeTimeInfo({required this.episode, required this.playing, required this.subtitleColor});

  final Episode episode;
  final bool playing;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;
    final TextStyle? textStyle = tt.bodySmall?.copyWith(color: subtitleColor, fontWeight: FontWeight.w600);
    final Color accentColor = playing ? cs.onPrimaryContainer : cs.primary;

    final bool hasDuration = episode.total.inSeconds > 0;
    final Duration timeLeft = hasDuration ? episode.total - episode.listened : Duration.zero;
    final bool isCompleted = hasDuration && episode.listened > Duration.zero && timeLeft.inSeconds <= 5;
    final bool isInProgress = hasDuration && !isCompleted && episode.listened.inMinutes >= 1;
    final String totalLabel = hasDuration ? episode.total.minutesLabel : '--:--';

    Widget? statusWidget;
    if (isCompleted) {
      statusWidget = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 14, color: accentColor),
          6.gap,
          Flexible(
            child: Text('Concluído', style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      );
    } else if (isInProgress) {
      final double progress = (episode.listened.inSeconds / episode.total.inSeconds).clamp(0.0, 1.0);
      statusWidget = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2.2,
              strokeCap: StrokeCap.round,
              color: accentColor,
              backgroundColor: subtitleColor.withValues(alpha: 0.2),
            ),
          ),
          6.gap,
          Flexible(
            child: Text('Faltam ${timeLeft.remainingLabel}', style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      );
    }

    return Row(
      children: [
        _DurationChip(label: totalLabel, playing: playing),
        if (statusWidget != null) ...[
          8.gap,
          Expanded(child: statusWidget),
        ],
      ],
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({required this.label, required this.playing});

  final String label;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: playing ? cs.onPrimaryContainer.withValues(alpha: 0.12) : cs.onSurface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: tt.labelSmall?.copyWith(
          color: playing ? cs.onPrimaryContainer : cs.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
        maxLines: 1,
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.episode});

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return SmoothImage(
      url: episode.image,
      imageBytes: episode.imageBytes,
      placeholderColor: cs.secondaryContainer,
      errorChild: Icon(Icons.podcasts_rounded, color: cs.onSecondaryContainer, size: 40),
    );
  }
}
