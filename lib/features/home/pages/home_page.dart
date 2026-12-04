import 'package:permission_handler/permission_handler.dart';
import 'package:podmatz/podmatz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Permission.notification.request();
    });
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

  void _openPlayer(BuildContext context, Episode episode) {
    Navigator.of(context).push(PlayerPage.route(episode));
  }

  void _onEpisodeLongPress(Episode episode) {
    final cubit = locator<AudioPlayerCubit>();
    final isCurrent = cubit.state.currentEpisode?.filePath == episode.filePath;
    if (isCurrent) {
      cubit.togglePlayPause();
    } else {
      cubit.playEpisode(episode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;

    return BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
      bloc: locator<AudioPlayerCubit>(),
      builder: (context, state) {
        final List<Episode> episodes = [...state.episodes]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        final Episode? playing = state.currentEpisode ?? (episodes.isNotEmpty ? episodes.first : null);

        if (state.isLoading) {
          return Scaffold(
            backgroundColor: cs.surface,
            appBar: const HomeAppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state.folderPath == null || episodes.isEmpty) {
          return Scaffold(
            backgroundColor: cs.surface,
            appBar: const HomeAppBar(),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.folder_open_rounded, size: 72, color: cs.primary),
                    16.gap,
                    Text(
                      state.folderPath == null ? 'Nenhuma pasta selecionada' : 'Nenhum podcast encontrado nesta pasta',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    8.gap,
                    Text(
                      'Selecione a pasta do seu dispositivo onde estão salvos os podcasts.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    24.gap,
                    FilledButton.icon(
                      onPressed: () {
                        locator<AudioPlayerCubit>().pickFolder();
                      },
                      icon: const Icon(Icons.folder_open_rounded),
                      label: const Text('Selecionar Pasta de Podcasts'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: cs.surface,
          appBar: const HomeAppBar(),
          body: Stack(
            children: [
              BlocBuilder<AudioPlayerCubit, AudioPlayerState>(
                bloc: locator<AudioPlayerCubit>(),
                buildWhen: (prev, curr) =>
                    prev.episodes != curr.episodes ||
                    prev.groupFoldersView != curr.groupFoldersView ||
                    prev.isPlaying != curr.isPlaying ||
                    prev.currentEpisode?.filePath != curr.currentEpisode?.filePath,
                builder: (context, listState) {
                  final List<Episode> listEpisodes = [...listState.episodes]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

                  final bool hasPlayer = listState.currentEpisode != null || listEpisodes.isNotEmpty;
                  final double listBottomPadding = BottomPadding.of(context) + (hasPlayer ? 136 : 16);

                  if (!listState.groupFoldersView) {
                    return ListView.builder(
                      scrollCacheExtent: ScrollCacheExtent.pixels(600.0),
                      padding: EdgeInsets.fromLTRB(16, 0, 16, listBottomPadding),
                      itemCount: listEpisodes.length,
                      itemBuilder: (context, index) {
                        final Episode ep = listEpisodes[index];
                        final bool isCurrent = listState.currentEpisode?.filePath == ep.filePath;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: EpisodeCard(
                            episode: ep,
                            playing: isCurrent,
                            isGroupFoldersView: false,
                            onTap: () => _openPlayer(context, ep),
                            onLongPress: () => _onEpisodeLongPress(ep),
                          ),
                        );
                      },
                    );
                  }

                  final Map<String, List<Episode>> groupedEpisodes = {};
                  for (final ep in listEpisodes) {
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
                    padding: EdgeInsets.fromLTRB(16, 0, 16, listBottomPadding),
                    itemCount: sortedGroupKeys.length,
                    itemBuilder: (context, index) {
                      final String folderName = sortedGroupKeys[index];
                      final bool isExpanded = _openGroupName == folderName;
                      final bool isClosing = _lastClosingGroupName == folderName;

                      if (groupedEpisodes[folderName] != null) {
                        _lastGroupEpisodes[folderName] = [...groupedEpisodes[folderName]!]
                          ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
                      }

                      final List<Episode> displayEpisodes = ((isExpanded || isClosing) ? _lastGroupEpisodes[folderName] : null) ?? const [];
                      final int episodeCount = groupedEpisodes[folderName]?.length ?? 0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: isExpanded ? cs.surfaceContainer : cs.surfaceContainer,
                          borderRadius: BorderRadius.circular(AppValues.defaultBorderRadius),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              InkWell(
                                onTap: () => _toggleGroup(folderName),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: isExpanded ? cs.primaryContainer : cs.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(12),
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
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w700),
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
                                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                                    child: Column(
                                      children: [
                                        for (final ep in displayEpisodes)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 8),
                                            child: EpisodeCard(
                                              episode: ep,
                                              playing: listState.currentEpisode?.filePath == ep.filePath,
                                              isGroupFoldersView: true,
                                              onTap: () => _openPlayer(context, ep),
                                              onLongPress: () => _onEpisodeLongPress(ep),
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
                },
              ),
              if (playing != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: BottomPadding.of(context) + 8,
                  child: Builder(
                    builder: (context) {
                      final bool isCurrentCard = state.currentEpisode?.filePath == playing.filePath;
                      final Duration currentPos = isCurrentCard && state.position.inSeconds > 0 ? state.position : playing.listened;
                      final Duration totalDur = isCurrentCard && state.duration.inSeconds > 0 ? state.duration : playing.total;
                      final Duration remaining = totalDur > currentPos ? totalDur - currentPos : Duration.zero;
                      final double cardProgress = totalDur.inSeconds > 0 ? (currentPos.inSeconds / totalDur.inSeconds).clamp(0.0, 1.0) : 0.0;

                      return GestureDetector(
                        onTap: () => _openPlayer(context, playing),
                        child: HomeMiniPlayerCard(
                          scheme: playing.scheme(context),
                          channel: playing.channel,
                          title: playing.title,
                          progress: cardProgress,
                          position: currentPos,
                          timeLeft: remaining,
                          totalTime: totalDur,
                          playing: state.isPlaying && state.currentEpisode?.filePath == playing.filePath,
                          onPlayPause: () {
                            locator<AudioPlayerCubit>().playEpisode(playing);
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
