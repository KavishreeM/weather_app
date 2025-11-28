import 'package:flutter_riverpod/legacy.dart';

class UnitState {
  final String temperature;
  final String wind;
  final String pressure;
  final String visibility;

  UnitState({
    required this.temperature,
    required this.wind,
    required this.pressure,
    required this.visibility,
  });

  UnitState copyWith({
    String? temperature,
    String? wind,
    String? pressure,
    String? visibility,
  }) {
    return UnitState(
      temperature: temperature ?? this.temperature,
      wind: wind ?? this.wind,
      pressure: pressure ?? this.pressure,
      visibility: visibility ?? this.visibility,
    );
  }
}

class UnitNotifier extends StateNotifier<UnitState> {
  UnitNotifier()
    : super(
        UnitState(
          temperature: "Celsius (°C)",
          wind: "Kilometers per hour (km/h)",
          pressure: "Hectopascals (hPa)",
          visibility: "Kilometers (km)",
        ),
      );

  void setTemperature(String value) =>
      state = state.copyWith(temperature: value);

  void setWind(String value) => state = state.copyWith(wind: value);

  void setPressure(String value) => state = state.copyWith(pressure: value);

  void setVisibility(String value) => state = state.copyWith(visibility: value);
}

final unitProvider = StateNotifierProvider<UnitNotifier, UnitState>(
  (ref) => UnitNotifier(),
);
