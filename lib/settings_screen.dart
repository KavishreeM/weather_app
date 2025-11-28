import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_app/Provider/theme_provider.dart';
import 'package:weather_app/Provider/unit_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  List<Color> getGradient(ThemeMode mode) {
    if (mode == ThemeMode.light) {
      return const [Color(0xFF89CFF0), Color(0xFF6AB7FF), Color(0xFF3A7BD5)];
    } else {
      return const [Color(0xFF0F0F10), Color(0xFF1C1C1E), Color(0xFF2A2A2E)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeNotifierProvider);
    final gradientColors = getGradient(themeMode);

    final unitState = ref.watch(unitProvider);
    final unitNotifier = ref.read(unitProvider.notifier);

    final themeText = themeMode == ThemeMode.light ? "Light" : "Dark";

    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Row(
                children: const [
                  Icon(Icons.settings, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    "Settings",
                    style: TextStyle(color: Colors.white, fontSize: 22),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Text(
                "Units",
                style: TextStyle(color: Colors.grey.shade300, fontSize: 14),
              ),

              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildUnitTile(
                      title: "Temperature",
                      value: unitState.temperature,
                      onTap: () => _showTemperatureMenu(context),
                    ),
                    _divider(),

                    _buildUnitTile(
                      title: "Wind",
                      value: unitState.wind,
                      onTap: () => _showWindMenu(context),
                    ),
                    _divider(),

                    _buildUnitTile(
                      title: "Air pressure",
                      value: unitState.pressure,
                      onTap: () => _showPressureMenu(context),
                    ),
                    _divider(),

                    _buildUnitTile(
                      title: "Visibility",
                      value: unitState.visibility,
                      onTap: () => _showVisibilityMenu(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),
              Text(
                "Mode",
                style: TextStyle(color: Colors.grey.shade300, fontSize: 14),
              ),

              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildUnitTile(
                      title: "Theme Mode",
                      value: themeText,
                      onTap: () => _showThemeModeMenu(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTemperatureMenu(BuildContext context) async {
    final unitState = ref.watch(unitProvider);
    final unitNotifier = ref.read(unitProvider.notifier);

    final result = await showMenu(
      context: context,
      color: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      position: const RelativeRect.fromLTRB(200, 300, 16, 0),
      items: [
        PopupMenuItem(
          value: "Celsius (°C)",
          child: _menuRow("Celsius (°C)", unitState.temperature),
        ),
        _menuDivider(),
        PopupMenuItem(
          value: "Fahrenheit (°F)",
          child: _menuRow("Fahrenheit (°F)", unitState.temperature),
        ),
      ],
    );

    if (result != null) unitNotifier.setTemperature(result);
  }

  void _showWindMenu(BuildContext context) async {
    final unitState = ref.watch(unitProvider);
    final unitNotifier = ref.read(unitProvider.notifier);

    final result = await showMenu(
      context: context,
      color: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      position: const RelativeRect.fromLTRB(200, 370, 16, 0),
      items: [
        PopupMenuItem(
          value: "Kilometers per hour (km/h)",
          child: _menuRow("Kilometers per hour (km/h)", unitState.wind),
        ),
        _menuDivider(),
        PopupMenuItem(
          value: "Meters per second (m/s)",
          child: _menuRow("Meters per second (m/s)", unitState.wind),
        ),
        _menuDivider(),
        PopupMenuItem(
          value: "Miles per hour (mph)",
          child: _menuRow("Miles per hour (mph)", unitState.wind),
        ),
      ],
    );

    if (result != null) unitNotifier.setWind(result);
  }

  void _showPressureMenu(BuildContext context) async {
    final unitState = ref.watch(unitProvider);
    final unitNotifier = ref.read(unitProvider.notifier);

    final result = await showMenu(
      context: context,
      color: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      position: const RelativeRect.fromLTRB(200, 440, 16, 0),
      items: [
        PopupMenuItem(
          value: "Hectopascals (hPa)",
          child: _menuRow("Hectopascals (hPa)", unitState.pressure),
        ),
        _menuDivider(),
        PopupMenuItem(
          value: "Millibars (mbar)",
          child: _menuRow("Millibars (mbar)", unitState.pressure),
        ),
      ],
    );

    if (result != null) unitNotifier.setPressure(result);
  }

  void _showVisibilityMenu(BuildContext context) async {
    final unitState = ref.watch(unitProvider);
    final unitNotifier = ref.read(unitProvider.notifier);

    final result = await showMenu(
      context: context,
      color: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      position: const RelativeRect.fromLTRB(200, 510, 16, 0),
      items: [
        PopupMenuItem(
          value: "Kilometers (km)",
          child: _menuRow("Kilometers (km)", unitState.visibility),
        ),
        _menuDivider(),
        PopupMenuItem(
          value: "Miles (mi)",
          child: _menuRow("Miles (mi)", unitState.visibility),
        ),
      ],
    );

    if (result != null) unitNotifier.setVisibility(result);
  }

  void _showThemeModeMenu(BuildContext context) async {
    final themeMode = ref.watch(themeNotifierProvider);
    final notifier = ref.read(themeNotifierProvider.notifier);

    String selected = themeMode == ThemeMode.light ? "Light" : "Dark";

    final result = await showMenu(
      context: context,
      color: Colors.black87,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      position: const RelativeRect.fromLTRB(200, 580, 16, 0),
      items: [
        PopupMenuItem(value: "Light", child: _menuRow("Light", selected)),
        _menuDivider(),
        PopupMenuItem(value: "Dark", child: _menuRow("Dark", selected)),
      ],
    );

    if (result != null) {
      if (result == "Light") notifier.setLightMode();
      if (result == "Dark") notifier.setDarkMode();
    }
  }

  Widget _menuRow(String text, String selected) {
    bool isSelected = text == selected;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.purple : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        if (isSelected) const Icon(Icons.check, color: Colors.purple, size: 20),
      ],
    );
  }

  PopupMenuItem _menuDivider() {
    return PopupMenuItem(
      enabled: false,
      height: 1,
      child: Container(height: 1, color: Colors.white12),
    );
  }

  Widget _buildUnitTile({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: Colors.white, size: 22),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 0.5,
      color: Colors.white24,
      margin: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
