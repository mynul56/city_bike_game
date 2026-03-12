import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {
  const LoadSettingsEvent();
}

class ToggleSfxEvent extends SettingsEvent {
  const ToggleSfxEvent();
}

class ToggleMusicEvent extends SettingsEvent {
  const ToggleMusicEvent();
}

class SetSfxEnabledEvent extends SettingsEvent {
  final bool enabled;
  const SetSfxEnabledEvent(this.enabled);
  @override
  List<Object?> get props => [enabled];
}

class SetMusicEnabledEvent extends SettingsEvent {
  final bool enabled;
  const SetMusicEnabledEvent(this.enabled);
  @override
  List<Object?> get props => [enabled];
}
