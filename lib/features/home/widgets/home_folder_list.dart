import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:podmatz/podmatz.dart';

class HomeFolderList extends StatefulWidget {
  const HomeFolderList({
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
  State<HomeFolderList> createState() => _HomeFolderListState();
}

class _HomeFolderListState extends State<HomeFolderList> {
  String? _openGroupName;
  String? _lastClosingGroupName;
  final Map<String, List<Episode>> _lastGroupEpisodes = {};
  final ScrollController _scrollController = ScrollController();
  double? _lockedScrollOffset;
  bool _suppressScrollLock = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  /// Keeps the scroll position locked while a group is animating open/closed.
  /// Prevents ListView from drifting when item heights change mid-layout.
  void _onScroll() {
    if (_lockedScrollOffset == null || !_scrollController.hasClients || _suppressScrollLock) return;
    final target = _lockedScrollOffset!;
    if ((_scrollController.offset - target).abs() > 0.5) {
      _suppressScrollLock = true;
      _scrollController.jumpTo(target.clamp(_scrollController.position.minScrollExtent, _scrollController.position.maxScrollExtent));
      _suppressScrollLock = false;
    }
  }

  void _toggleGroup(String groupName) {
    final isExpanded = _openGroupName == groupName;
    // Lock the scroll at the current position before the expansion
    _lockedScrollOffset = _scrollController.hasClients ? _scrollController.offset : null;
    setState(() {
      if (isExpanded) {
        _lastClosingGroupName = groupName;
        _openGroupName = null;
      } else {
        _lastClosingGroupName = _openGroupName;
        _openGroupName = groupName;
      }
    });
    // Release the lock after the animation finishes
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        _lockedScrollOffset = null;
        if (_lastClosingGroupName != null) {
          setState(() => _lastClosingGroupName = null);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final Map<String, List<Episode>> groupedEpisodes = {};

    for (final ep in widget.episodes) {
      final groupName = ep.channel.isNotEmpty ? ep.channel : AppValues.rootFolderName;
      groupedEpisodes.putIfAbsent(groupName, () => []).add(ep);
    }

    final sortedGroupKeys = groupedEpisodes.keys.toList()
      ..sort((a, b) {
        if (a == AppValues.rootFolderName) return 1;
        if (b == AppValues.rootFolderName) return -1;
        return a.compareTo(b);
      });

    return ListView.builder(
      controller: _scrollController,
      scrollCacheExtent: ScrollCacheExtent.pixels(600.0),
      padding: EdgeInsets.fromLTRB(16, 0, 16, widget.bottomPadding),
      itemCount: sortedGroupKeys.length,
      itemBuilder: (context, index) {
        final String folderName = sortedGroupKeys[index];
        final bool isExpanded = _openGroupName == folderName;
        final bool isClosing = _lastClosingGroupName == folderName;

        if (groupedEpisodes[folderName] != null) {
          _lastGroupEpisodes[folderName] = [...groupedEpisodes[folderName]!]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        }

        final List<Episode> displayEpisodes = ((isExpanded || isClosing) ? _lastGroupEpisodes[folderName] : null) ?? const [];
        final int episodeCount = groupedEpisodes[folderName]?.length ?? 0;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: isExpanded ? cs.primaryContainer.withValues(alpha: 0.35) : cs.surfaceContainer,
            borderRadius: BorderRadius.circular(AppValues.defaultBorderRadius),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: () => _toggleGroup(folderName),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isExpanded ? cs.primaryContainer : cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppValues.defaultBorderRadius),
                          ),
                          child: Icon(Icons.folder_outlined, size: 25, color: isExpanded ? cs.onPrimaryContainer : cs.onSurface),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            folderName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$episodeCount ${episodeCount == 1 ? 'episódio' : 'episódios'}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 6),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(Icons.keyboard_arrow_down_rounded, color: cs.onSurface.withValues(alpha: 0.7)),
                        ),
                      ],
                    ),
                  ),
                ),
                ClipRect(
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    heightFactor: isExpanded ? 1.0 : 0.0,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                      child: Column(
                        children: [
                          for (final ep in displayEpisodes)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: EpisodeCard(
                                episode: ep,
                                playing: widget.currentEpisodeFilePath == ep.filePath,
                                isGroupFoldersView: true,
                                onTap: () => widget.onEpisodeTap(ep),
                                onLongPress: () => widget.onEpisodeLongPress(ep),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
