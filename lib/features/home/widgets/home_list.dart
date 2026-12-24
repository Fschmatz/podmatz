import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:podmatz/podmatz.dart';

class HomeList extends StatelessWidget {
  const HomeList({
    super.key,
    required this.episodes,
    required this.currentEpisodeFilePath,
    required this.bottomPadding,
    required this.onEpisodeTap,
    required this.onEpisodeLongPress,
  });

  final List<Episode> episodes;
  final String? currentEpisodeFilePath;
  final double bottomPadding;
  final void Function(Episode episode) onEpisodeTap;
  final void Function(Episode episode) onEpisodeLongPress;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollCacheExtent: ScrollCacheExtent.pixels(600.0),
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
      itemCount: episodes.length,
      itemBuilder: (context, index) {
        final Episode ep = episodes[index];
        final bool isCurrent = currentEpisodeFilePath == ep.filePath;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: EpisodeCard(
            episode: ep,
            playing: isCurrent,
            isGroupFoldersView: false,
            onTap: () => onEpisodeTap(ep),
            onLongPress: () => onEpisodeLongPress(ep),
          ),
        );
      },
    );
  }
}
