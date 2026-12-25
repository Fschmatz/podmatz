import 'package:get_it/get_it.dart';

import '../../features/player/cubit/audio_player_cubit.dart';

final GetIt locator = GetIt.instance;

void setupLocator() {
  locator.registerSingleton<AudioPlayerCubit>(AudioPlayerCubit());
}
