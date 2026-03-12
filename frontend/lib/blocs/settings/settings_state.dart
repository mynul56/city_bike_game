import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final bool sfxEnabled;
  final bool musicEnabled;

  const SettingsState({
    this.sfxEnabled = true,
    this.musicEnabled = true,
  });

  const SettingsState.initial() : this();

  SettingsState copyWith({bool? sfxEnabled, bool? musicEnabled}) => SettingsState(
        sfxEnabled: sfxEnabled ?? this.sfxEnabled,
        musicEnabled: musicEnabled ?? this.musicEnabled,
      );

  @override
  List<Object?> get props => [sfxEnabled, musicEnabled];
}
