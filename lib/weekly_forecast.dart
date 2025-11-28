import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_app/Provider/theme_provider.dart';

class WeeklyForecast extends ConsumerStatefulWidget {
  final Map<String, dynamic> currentValue;
  final String city;
  final List<dynamic> pastWeek;
  final List<dynamic> next7days;

  const WeeklyForecast({
    super.key,
    required this.city,
    required this.currentValue,
    required this.pastWeek,
    required this.next7days,
  });

  @override
  ConsumerState<WeeklyForecast> createState() => _WeeklyForecastState();
}

class _WeeklyForecastState extends ConsumerState<WeeklyForecast> {
  String formatApiData(String dataString) {
    DateTime date = DateTime.parse(dataString);
    return DateFormat('d MMMM , EEEE').format(date);
  }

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
    final isLight = themeMode == ThemeMode.light;
    final textColor = isLight ? Colors.black : Colors.white;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Weekly Forecast",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Text(
                        widget.city,
                        style: TextStyle(
                          fontSize: 32,
                          color: textColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "${widget.currentValue['temp_c'] ?? '--'}°C",
                        style: TextStyle(
                          fontSize: 46,
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.currentValue['condition']?['text'] ?? '',
                        style: TextStyle(fontSize: 18, color: textColor),
                      ),
                      const SizedBox(height: 10),
                      if (widget.currentValue['condition']?['icon'] != null)
                        Image.network(
                          "https:${widget.currentValue['condition']?['icon']}",
                          width: 120,
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                Text(
                  "Next 7 Days Forecast",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),

                ListView.builder(
                  itemCount: widget.next7days.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final day = widget.next7days[index];

                    return Card(
                      color: isLight ? Colors.white70 : Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: Image.network(
                          "https:${day['day']?['condition']?['icon']}",
                          width: 45,
                        ),
                        title: Text(
                          formatApiData(day['date']),
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          "${day['day']?['condition']?['text']}  "
                          "${day['day']?['mintemp_c']}°C - ${day['day']?['maxtemp_c']}°C",
                          style: TextStyle(color: textColor),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),

                Text(
                  "Previous 7 Days Forecast",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),

                ListView.builder(
                  itemCount: widget.pastWeek.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final day = widget.pastWeek[index];
                    final f = day['forecast']?['forecastday'];

                    if (f == null || f.isEmpty) return const SizedBox.shrink();

                    final d = f[0];

                    return Card(
                      color: isLight ? Colors.white70 : Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: Image.network(
                          "https:${d['day']?['condition']?['icon']}",
                          width: 45,
                        ),
                        title: Text(
                          formatApiData(d['date']),
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          "${d['day']?['condition']?['text']}  "
                          "${d['day']?['mintemp_c']}°C - ${d['day']?['maxtemp_c']}°C",
                          style: TextStyle(color: textColor),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
