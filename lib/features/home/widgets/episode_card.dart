import 'package:podmatz/podmatz.dart';
import 'package:flutter/material.dart';

class EpisodeCard extends StatefulWidget {
  const EpisodeCard({
    super.key,
    required this.episode,
    required this.playing,
    required this.onTap,
    this.onLongPress,
    required this.isGroupFoldersView,
    this.borderRadius,
    this.compact,
  });

  final Episode episode;
  final bool playing;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isGroupFoldersView;
  final BorderRadius? borderRadius;
  final bool? compact;

  bool get isCompact => compact ?? locator<AudioPlayerCubit>().state.compactCards;

  @override
  State<EpisodeCard> createState() => _EpisodeCardState();
}

class _EpisodeCardState extends State<EpisodeCard> {
  @override
  Widget build(BuildContext context) {
    final Episode episode = widget.episode;
    final ColorScheme cs = episode.scheme(context);
    final bool showCover = locator<AudioPlayerCubit>().state.showEpisodeCover;
    final BorderRadius effectiveRadius = widget.borderRadius ?? BorderRadius.circular(AppValues.defaultBorderRadius);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: widget.playing ? cs.primaryContainer.withValues(alpha: 0.5) : cs.surfaceContainerHighest,
        borderRadius: effectiveRadius,
      ),
      child: Stack(
        children: [
          _content(context, cs, showCover),

          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(onTap: widget.onTap, onLongPress: widget.onLongPress),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, ColorScheme cs, bool showCover) {
    final Episode episode = widget.episode;
    final TextTheme tt = Theme.of(context).textTheme;
    final int titleMaxLines = widget.isCompact ? 1 : 2;
    final TextStyle? titleStyle = widget.isCompact ? tt.titleSmall : tt.titleMedium;
    final double coverSize = widget.isCompact ? AppValues.coverSizeCompact : AppValues.coverSize;
    final EdgeInsetsGeometry textPadding = EdgeInsets.fromLTRB(showCover ? 12 : 16, showCover ? 12 : 16, 16, showCover ? 12 : 16);
    final Color subtitleColor = cs.onSurfaceVariant;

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
                      _Cover(episode: episode, scheme: cs),
                      if (widget.playing)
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
                      style: titleStyle?.copyWith(color: widget.playing ? cs.onPrimaryContainer : cs.onSurface, fontWeight: FontWeight.w700),
                      maxLines: titleMaxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Builder(
                      builder: (_) {
                        final String totalStr = episode.total.inSeconds > 0 ? episode.total.minutesLabel : '--:--';
                        final bool hasStarted = episode.listened.inMinutes >= 1;
                        final String timeText = hasStarted ? '${episode.listened.minutesLabel} / $totalStr' : totalStr;
                        final Duration timeLeft = episode.total - episode.listened;
                        final bool showTimeLeft = hasStarted && episode.total.inSeconds > 0 && timeLeft.inSeconds > 0;

                        return Row(
                          children: [
                            Text(
                              timeText,
                              style: tt.bodySmall?.copyWith(color: subtitleColor, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (showTimeLeft) ...[
                              Text(
                                '  •  Faltam ${timeLeft.minutesLabel}',
                                style: tt.bodySmall?.copyWith(color: subtitleColor, fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        );
                      },
                    ),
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

class _Cover extends StatelessWidget {
  const _Cover({required this.episode, required this.scheme});

  final Episode episode;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return SmoothImage(
      url: episode.image,
      imageBytes: episode.imageBytes,
      placeholderColor: scheme.secondaryContainer.withValues(alpha: 0.7),
      placeholderChild: Icon(Icons.podcasts_rounded, color: scheme.onSecondaryContainer, size: 40),
      errorChild: Icon(Icons.podcasts_rounded, color: scheme.onSecondaryContainer, size: 40),
    );
  }
}
