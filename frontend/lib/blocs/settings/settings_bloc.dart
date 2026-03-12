import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/storage_service.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final StorageService _storage;

  SettingsBloc(this._storage) : super(const SettingsState.initial()) {
    on<LoadSettingsEvent>(_onLoad);
    on<ToggleSfxEvent>(_onToggleSfx);
    on<ToggleMusicEvent>(_onToggleMusic);
    on<SetSfxEnabledEvent>(_onSetSfx);
    on<SetMusicEnabledEvent>(_onSetMusic);
  }

  void _onLoad(LoadSettingsEvent event, Emitter<SettingsState> emit) {
    emit(SettingsState(
      sfxEnabled: _storage.sfxEnabled,
      musicEnabled: _storage.musicEnabled,
    ));
  }

  Future<void> _onToggleSfx(ToggleSfxEvent event, Emitter<SettingsState> emit) async {
    final updated = !state.sfxEnabled;
    await _storage.setSfxEnabled(updated);
    emit(state.copyWith(sfxEnabled: updated));
  }

  Future<void> _onToggleMusic(ToggleMusicEvent event, Emitter<SettingsState> emit) async {
    final updated = !state.musicEnabled;
    await _storage.setMusicEnabled(updated);
    emit(state.copyWith(musicEnabled: updated));
  }

  Future<void> _onSetSfx(SetSfxEnabledEvent event, Emitter<SettingsState> emit) async {
    await _storage.setSfxEnabled(event.enabled);
    emit(state.copyWith(sfxEnabled: event.enabled));
  }

  Future<void> _onSetMusic(SetMusicEnabledEvent event, Emitter<SettingsState> emit) async {
    await _storage.setMusicEnabled(event.enabled);
    emit(state.copyWith(musicEnabled: event.enabled));
  }
}
