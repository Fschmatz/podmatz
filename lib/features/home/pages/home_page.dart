import 'package:permission_handler/permission_handler.dart';
import 'package:podmatz/podmatz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Permission.notification.request();
    });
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
            appBar: const HomeAppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state.folderPath == null || episodes.isEmpty) {
          return Scaffold(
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
                    return HomeList(
                      episodes: listEpisodes,
                      currentEpisodeFilePath: listState.currentEpisode?.filePath,
                      bottomPadding: listBottomPadding,
                      onEpisodeTap: (ep) => _openPlayer(context, ep),
                      onEpisodeLongPress: _onEpisodeLongPress,
                    );
                  }

                  return HomeFolderList(
                    episodes: listEpisodes,
                    currentEpisodeFilePath: listState.currentEpisode?.filePath,
                    bottomPadding: listBottomPadding,
                    onEpisodeTap: (ep) => _openPlayer(context, ep),
                    onEpisodeLongPress: _onEpisodeLongPress,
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
