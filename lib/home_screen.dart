import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/Provider/theme_provider.dart';
import 'package:weather_app/Provider/unit_provider.dart';
import 'package:weather_app/Service/api_service.dart';
import 'package:weather_app/search_screen.dart';
import 'package:weather_app/settings_screen.dart';
import 'package:weather_app/weekly_forecast.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:weather_app/vertical_sun_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final String city;
  const HomeScreen({super.key, required this.city});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _weatherService = WeatherApiService();
  Map<String, dynamic> currentValue = {};
  List<dynamic> hourly = [];
  List<dynamic> next7days = [];
  List<dynamic> pastWeek = [];
  bool isLoading = false;
  late String city;
  double? latitude;
  double? longitude;
  String? currentAddress;

  @override
  void initState() {
    super.initState();
    city = widget.city;
    _fetchWeather();
    checkLocationServiceEnabled();
  }

  List<Color> getGradient(ThemeMode mode) {
    return mode == ThemeMode.light
        ? const [Color(0xFF89CFF0), Color(0xFF6AB7FF), Color(0xFF3A7BD5)]
        : const [Color(0xFF0F0F10), Color(0xFF1C1C1E), Color(0xFF2A2A2E)];
  }

  Future<void> _fetchWeather() async {
    setState(() => isLoading = true);
    try {
      final forecast = await _weatherService.getHourlyForcast(city);
      final past = await _weatherService.getPastSevenDaysWeather(city);

      setState(() {
        currentValue = forecast['current'] ?? {};
        hourly = forecast['forecast']?['forecastday']?[0]?['hour'] ?? [];
        next7days = forecast['forecast']?['forecastday'] ?? [];
        pastWeek = past;
        city = forecast['location']?['name'] ?? city;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("City not found or invalid")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  String formatTime(String timeString) {
    try {
      final time = DateTime.parse(timeString);
      return DateFormat.j().format(time);
    } catch (_) {
      return timeString;
    }
  }

  bool isDayTime(String timeString) {
    try {
      final hour = DateTime.parse(timeString).hour;
      return hour >= 6 && hour < 18;
    } catch (_) {
      return true;
    }
  }

  double _toFahrenheit(double c) => (c * 9 / 5) + 32;
  double _kmhToMs(double kmh) => kmh / 3.6;
  double _kmhToMph(double kmh) => kmh / 1.609;
  double _kmToMiles(double km) => km * 0.621371;

  List<double> _hourlyTempsForGraph(List<dynamic> hourlyList, String tempUnit) {
    final List<double> temps = [];
    for (var h in hourlyList) {
      double c = 0;
      try {
        c = (h['temp_c'] ?? 0).toDouble();
      } catch (_) {
        c = 0;
      }
      if (tempUnit.contains("Fahrenheit")) {
        temps.add(double.parse(_toFahrenheit(c).toStringAsFixed(1)));
      } else {
        temps.add(double.parse(c.toStringAsFixed(1)));
      }
    }
    return temps;
  }

  String _formatTempDisplay(
    double celsius,
    String tempUnit, {
    int precision = 0,
  }) {
    if (tempUnit.contains("Fahrenheit")) {
      return "${_toFahrenheit(celsius).toStringAsFixed(precision)}°F";
    } else {
      return "${celsius.toStringAsFixed(precision)}°C";
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeNotifierProvider);
    final unitState = ref.watch(unitProvider);
    final gradientColors = getGradient(themeMode);

    double tempC = (currentValue['temp_c'] ?? 0).toDouble();
    String temperatureDisplay = _formatTempDisplay(
      tempC,
      unitState.temperature,
      precision: 0,
    );

    final graphTemps = _hourlyTempsForGraph(hourly, unitState.temperature);

    double windKph = (currentValue['wind_kph'] ?? 0).toDouble();
    String windDisplay;
    if (unitState.wind.contains("m/s")) {
      windDisplay = "${_kmhToMs(windKph).toStringAsFixed(1)} m/s";
    } else if (unitState.wind.contains("mph")) {
      windDisplay = "${_kmhToMph(windKph).toStringAsFixed(1)} mph";
    } else {
      windDisplay = "${windKph.toStringAsFixed(0)} km/h";
    }

    double visibilityKm = (currentValue['vis_km'] ?? 0).toDouble();
    String visibilityDisplay =
        unitState.visibility.contains("Miles")
            ? "${_kmToMiles(visibilityKm).toStringAsFixed(1)} mi"
            : "${visibilityKm.toStringAsFixed(1)} km";

    double pressureMb =
        (currentValue['pressure_mb'] ?? currentValue['pressure_mb'] ?? 0)
            .toDouble();
    String pressureDisplay =
        unitState.pressure.contains("mbar")
            ? "${pressureMb.toStringAsFixed(0)} mbar"
            : "${pressureMb.toStringAsFixed(0)} hPa";

    double feelsC = (currentValue['feelslike_c'] ?? 0).toDouble();
    String feelsDisplay = _formatTempDisplay(
      feelsC,
      unitState.temperature,
      precision: 0,
    );

    String uvDisplay =
        (currentValue['uv'] != null) ? currentValue['uv'].toString() : "--";

    String rainDisplay = "--";
    if (currentValue.containsKey('precip_mm') &&
        (currentValue['precip_mm'] != null)) {
      rainDisplay = "${(currentValue['precip_mm'] ?? 0).toStringAsFixed(1)} mm";
    } else {
      try {
        final day = next7days.isNotEmpty ? next7days[0]['day'] : null;
        final chance =
            day != null
                ? (day['daily_chance_of_rain'] ?? day['daily_chance_of_rain'])
                    .toString()
                : null;
        if (chance != null) rainDisplay = "$chance%";
      } catch (_) {
        rainDisplay = "--";
      }
    }

    String cloudDisplay =
        (currentValue['cloud'] != null)
            ? "${currentValue['cloud'].toString()}%"
            : "--";

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child:
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => SearchScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.search),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.settings,
                                color: Theme.of(context).colorScheme.secondary,
                                size: 28,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => const SettingsScreen(),
                                  ),
                                ).then((_) {
                                  setState(() {});
                                });
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        if (currentValue.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      city,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          temperatureDisplay,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 50,
                                            color:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.secondary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          currentValue['condition']?['text'] ??
                                              '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 20,
                                            color:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.secondary,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Image.network(
                                          "https:${currentValue['condition']?['icon'] ?? ''}",
                                          width: 120,
                                          height: 120,
                                          fit: BoxFit.cover,
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 12),
                                  VerticalSunWidget(height: 200),
                                ],
                              ),

                              const SizedBox(height: 20),

                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 200,
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: SizedBox(
                                          width:
                                              (hourly.length > 0)
                                                  ? hourly.length * 60.0
                                                  : 60.0,
                                          child: LineChart(
                                            LineChartData(
                                              gridData: const FlGridData(
                                                show: true,
                                              ),
                                              titlesData: FlTitlesData(
                                                leftTitles: AxisTitles(
                                                  sideTitles: SideTitles(
                                                    showTitles: true,
                                                    interval: 5,
                                                    reservedSize: 40,
                                                  ),
                                                ),
                                                bottomTitles: AxisTitles(
                                                  sideTitles: SideTitles(
                                                    showTitles: true,
                                                    getTitlesWidget: (
                                                      value,
                                                      meta,
                                                    ) {
                                                      if (hourly.isEmpty)
                                                        return const SizedBox();
                                                      final index =
                                                          value.toInt() %
                                                          hourly.length;
                                                      final t =
                                                          hourly[index]['time'] ??
                                                          '';
                                                      String label;
                                                      try {
                                                        label = DateFormat(
                                                          'ha',
                                                        ).format(
                                                          DateTime.parse(t),
                                                        );
                                                      } catch (_) {
                                                        label = t.toString();
                                                      }
                                                      return Text(
                                                        label,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 8,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                              borderData: FlBorderData(
                                                show: true,
                                              ),
                                              lineBarsData: [
                                                LineChartBarData(
                                                  spots:
                                                      graphTemps
                                                          .asMap()
                                                          .entries
                                                          .map((e) {
                                                            return FlSpot(
                                                              e.key.toDouble(),
                                                              e.value,
                                                            );
                                                          })
                                                          .toList(),
                                                  isCurved: true,
                                                  color: Colors.orangeAccent,
                                                  barWidth: 3,
                                                  dotData: FlDotData(
                                                    show: true,
                                                    getDotPainter: (
                                                      spot,
                                                      percent,
                                                      barData,
                                                      index,
                                                    ) {
                                                      final hourTime =
                                                          hourly[spot.x
                                                              .toInt()]['time'];
                                                      return FlDotCirclePainter(
                                                        radius: 4,
                                                        color:
                                                            isDayTime(hourTime)
                                                                ? Colors.orange
                                                                : Colors.blue,
                                                        strokeWidth: 0,
                                                      );
                                                    },
                                                  ),
                                                  belowBarData: BarAreaData(
                                                    show: true,
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        Colors.orange
                                                            .withOpacity(0.3),
                                                        Colors.transparent,
                                                      ],
                                                      begin:
                                                          Alignment.topCenter,
                                                      end:
                                                          Alignment
                                                              .bottomCenter,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    SizedBox(
                                      height: 50,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: hourly.length,
                                        itemBuilder: (context, index) {
                                          final icon =
                                              hourly[index]['condition']?['icon'] ??
                                              '';
                                          return Container(
                                            width: 60,
                                            alignment: Alignment.center,
                                            child: Image.network(
                                              "https:$icon",
                                              width: 30,
                                              height: 30,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                        const SizedBox(height: 20),

                        if (currentValue.isNotEmpty)
                          Card(
                            color:
                                Theme.of(context).brightness == Brightness.light
                                    ? Colors.white.withOpacity(0.12)
                                    : Colors.black26,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _miniInfoColumn(
                                        "Feels like",
                                        Icons.thermostat,
                                        feelsDisplay,
                                      ),
                                      _miniInfoColumn(
                                        "Humidity",
                                        Icons.water_drop,
                                        "${currentValue['humidity']?.toString() ?? '--'}%",
                                      ),
                                      _miniInfoColumn(
                                        "UV",
                                        Icons.sunny,
                                        uvDisplay,
                                      ),
                                      _miniInfoColumn(
                                        "Rain",
                                        Icons.cloudy_snowing,
                                        rainDisplay,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _miniInfoColumn(
                                        "Pressure",
                                        Icons.speed,
                                        pressureDisplay,
                                      ),
                                      _miniInfoColumn(
                                        "Wind",
                                        Icons.air,
                                        windDisplay,
                                      ),
                                      _miniInfoColumn(
                                        "Visibility",
                                        Icons.remove_red_eye_outlined,
                                        visibilityDisplay,
                                      ),
                                      _miniInfoColumn(
                                        "Cloud",
                                        Icons.cloud,
                                        cloudDisplay,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                        const SizedBox(height: 20),

                        const SizedBox(height: 10),

                        if (hourly.isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Colors.orangeAccent,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        "Today Forecast",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.secondary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) => WeeklyForecast(
                                                  city: city,
                                                  currentValue: currentValue,
                                                  pastWeek: pastWeek,
                                                  next7days: next7days,
                                                ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          "Weekly Forecast",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.secondary,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              SizedBox(
                                height: 140,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: hourly.length,
                                  itemBuilder: (context, index) {
                                    final hour = hourly[index];
                                    final now = DateTime.now();
                                    final hourTime = DateTime.parse(
                                      hour['time'],
                                    );
                                    final isCurrentHour =
                                        now.hour == hourTime.hour &&
                                        now.day == hourTime.day;

                                    double hTempC =
                                        (hour['temp_c'] ?? 0).toDouble();
                                    String tempLabel = _formatTempDisplay(
                                      hTempC,
                                      unitState.temperature,
                                      precision: 0,
                                    );

                                    return Padding(
                                      padding: const EdgeInsets.all(6.0),
                                      child: Container(
                                        width: 90,
                                        decoration: BoxDecoration(
                                          color:
                                              isCurrentHour
                                                  ? Colors.orangeAccent
                                                  : Colors.black26,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: 70,
                                              child: Text(
                                                isCurrentHour
                                                    ? "Now"
                                                    : formatTime(hour['time']),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color:
                                                      Theme.of(
                                                        context,
                                                      ).colorScheme.secondary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Image.network(
                                              "https:${hour['condition']?['icon'] ?? ''}",
                                              width: 40,
                                              height: 40,
                                            ),
                                            const SizedBox(height: 8),
                                            SizedBox(
                                              width: 70,
                                              child: Text(
                                                tempLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  color:
                                                      Theme.of(
                                                        context,
                                                      ).colorScheme.secondary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
        ),
      ),
    );
  }

  Widget _miniInfoColumn(String title, IconData icon, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  checkLocationServiceEnabled() async {
    bool locationServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!locationServiceEnabled) {
      showLocationServiceDisabledDialog();
    }
    await requestLocationPermission();
  }

  showLocationServiceDisabledDialog() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Location Service Disabled"),
            content: const Text("Please enable location to use app features"),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await Geolocator.openLocationSettings();
                },
                child: const Text("Settings"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
            ],
          ),
    );
  }

  requestLocationPermission() async {
    final status = await Permission.location.request();

    if (status.isGranted) {
      getCurrentLocation();
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    } else if (status.isDenied) {
      bool retry = await showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text("Permission Required"),
              content: const Text(
                "This app needs location permission to work fully.",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Retry"),
                ),
              ],
            ),
      );

      if (retry) {
        final newStatus = await Permission.location.request();
        if (newStatus.isGranted) {
          getCurrentLocation();
        }
      }
    }
  }

  getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark p = placemarks.first;

      setState(() {
        longitude = position.longitude;
        latitude = position.latitude;
        currentAddress =
            "${p.name}, ${p.street}, ${p.locality}, ${p.subLocality}, ${p.administrativeArea}, ${p.country}";
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Unable to fetch location")));
    }
  }
}
