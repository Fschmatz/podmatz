import 'package:podmatz/podmatz.dart';
import 'package:flutter/material.dart';

class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.playing,
    required this.onPlayPause,
    this.onSeekForward,
    this.onSeekBackward,
    this.seekIntervalSeconds = 15,
  });

  final bool playing;
  final VoidCallback onPlayPause;
  final VoidCallback? onSeekForward;
  final VoidCallback? onSeekBackward;
  final int seekIntervalSeconds;

  static const double _heroGap = 8;
  static const double _innerGap = 6;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final Color tonal = cs.surfaceContainerHighest;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double heroSide = (constraints.maxWidth - _heroGap) / 2;

        return SizedBox(
          height: heroSide,
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: heroSide,
                  child: SeekButton(
                    forward: false,
                    color: tonal,
                    iconColor: cs.onSurface,
                    intervalSeconds: seekIntervalSeconds,
                    onTap: onSeekBackward ?? () {},
                  ),
                ),
              ),
              _innerGap.gap,
              SizedBox(
                width: heroSide,
                height: heroSide,
                child: PlayButton(playing: playing, onTap: onPlayPause),
              ),
              _innerGap.gap,
              Expanded(
                child: SizedBox(
                  height: heroSide,
                  child: SeekButton(
                    forward: true,
                    color: tonal,
                    iconColor: cs.onSurface,
                    intervalSeconds: seekIntervalSeconds,
                    onTap: onSeekForward ?? () {},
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
