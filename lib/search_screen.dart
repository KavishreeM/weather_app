import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/Provider/theme_provider.dart';
import 'package:weather_app/home_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  bool isLoading = false;

  List<String> searchedCities = [];

  @override
  void initState() {
    super.initState();
    loadCities();
  }

  Future<void> loadCities() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      searchedCities = prefs.getStringList("cities") ?? [];
    });
  }

  Future<void> saveCities() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList("cities", searchedCities);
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
    final isLight = themeMode == ThemeMode.light;

    final gradientColors = getGradient(themeMode);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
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
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(
                                Icons.arrow_back,
                                color: isLight ? Colors.black : Colors.white,
                                size: 28,
                              ),
                            ),

                            Row(
                              children: [
                                if (searchedCities.isNotEmpty)
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor:
                                          isLight ? Colors.black : Colors.white,
                                    ),
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder:
                                            (context) => AlertDialog(
                                              title: const Text(
                                                "Clear all saved cities?",
                                              ),
                                              content: const Text(
                                                "This will remove all saved search history.",
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                        false,
                                                      ),
                                                  child: const Text("Cancel"),
                                                ),
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                        true,
                                                      ),
                                                  child: const Text("Clear"),
                                                ),
                                              ],
                                            ),
                                      );

                                      if (confirmed == true) {
                                        setState(() => searchedCities.clear());
                                        await saveCities();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "All saved cities cleared",
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.delete_sweep,
                                      size: 18,
                                    ),
                                    label: const Text("Clear All"),
                                  ),

                                const SizedBox(width: 8),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                style: TextStyle(
                                  color: isLight ? Colors.black : Colors.white,
                                ),
                                onSubmitted: (value) async {
                                  if (value.trim().isEmpty) return;

                                  String city = value.trim();

                                  setState(() {
                                    searchedCities.removeWhere(
                                      (element) =>
                                          element.toLowerCase() ==
                                          city.toLowerCase(),
                                    );
                                    searchedCities.insert(0, city);
                                  });
                                  await saveCities();

                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => HomeScreen(city: city),
                                    ),
                                  );

                                  _controller.clear();
                                },
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor:
                                      isLight ? Colors.white : Colors.white10,
                                  labelText: "Search City",
                                  labelStyle: TextStyle(
                                    color:
                                        isLight
                                            ? Colors.black54
                                            : Colors.white70,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color:
                                        isLight
                                            ? Colors.black54
                                            : Colors.white70,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color:
                                          isLight
                                              ? Colors.black12
                                              : Colors.white24,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color:
                                          isLight
                                              ? Colors.black26
                                              : Colors.white38,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    isLight ? Colors.black87 : Colors.white24,
                                foregroundColor:
                                    isLight ? Colors.white : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                              ),
                              onPressed: () async {
                                final value = _controller.text.trim();
                                if (value.isEmpty) return;
                                final city = value;
                                setState(() {
                                  searchedCities.removeWhere(
                                    (element) =>
                                        element.toLowerCase() ==
                                        city.toLowerCase(),
                                  );
                                  searchedCities.insert(0, city);
                                });
                                await saveCities();
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => HomeScreen(city: city),
                                  ),
                                );
                                _controller.clear();
                              },
                              child: const Icon(Icons.arrow_forward),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        if (searchedCities.isNotEmpty)
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: searchedCities.length,
                            itemBuilder: (context, index) {
                              final city = searchedCities[index];

                              return Dismissible(
                                key: ValueKey(city + index.toString()),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                confirmDismiss: (direction) async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder:
                                        (context) => AlertDialog(
                                          title: const Text("Delete city?"),
                                          content: Text(
                                            "Remove \"$city\" from saved cities?",
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed:
                                                  () => Navigator.pop(
                                                    context,
                                                    false,
                                                  ),
                                              child: const Text("Cancel"),
                                            ),
                                            TextButton(
                                              onPressed:
                                                  () => Navigator.pop(
                                                    context,
                                                    true,
                                                  ),
                                              child: const Text("Delete"),
                                            ),
                                          ],
                                        ),
                                  );
                                  return confirm == true;
                                },
                                onDismissed: (_) async {
                                  setState(
                                    () => searchedCities.removeAt(index),
                                  );
                                  await saveCities();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('"$city" removed')),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            isLight
                                                ? Colors.black.withOpacity(0.05)
                                                : Colors.black.withOpacity(0.4),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                    gradient:
                                        isLight
                                            ? LinearGradient(
                                              colors: [
                                                Colors.white,
                                                Colors.blue.shade50,
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            )
                                            : const LinearGradient(
                                              colors: [
                                                Color(0xFF136a8a),
                                                Color(0xFF267871),
                                              ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    title: Text(
                                      city,
                                      style: TextStyle(
                                        color:
                                            isLight
                                                ? Colors.black
                                                : Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    leading: Icon(
                                      Icons.location_city,
                                      color:
                                          isLight
                                              ? Colors.black54
                                              : Colors.white,
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            Icons.delete_outline,
                                            color:
                                                isLight
                                                    ? Colors.black54
                                                    : Colors.white,
                                          ),
                                          onPressed: () async {
                                            final confirm = await showDialog<
                                              bool
                                            >(
                                              context: context,
                                              builder:
                                                  (context) => AlertDialog(
                                                    title: const Text(
                                                      "Delete city?",
                                                    ),
                                                    content: Text(
                                                      'Remove "$city" from saved cities?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              context,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          "Cancel",
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              context,
                                                              true,
                                                            ),
                                                        child: const Text(
                                                          "Delete",
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            );
                                            if (confirm == true) {
                                              setState(
                                                () => searchedCities.removeAt(
                                                  index,
                                                ),
                                              );
                                              await saveCities();
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    '"$city" removed',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                        const SizedBox(width: 4),

                                        IconButton(
                                          icon: Icon(
                                            Icons.arrow_forward_ios,
                                            size: 18,
                                            color:
                                                isLight
                                                    ? Colors.black54
                                                    : Colors.white,
                                          ),
                                          onPressed: () {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        HomeScreen(city: city),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  HomeScreen(city: city),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24.0),
                            child: Center(
                              child: Text(
                                "No saved cities yet.\nSearch a city to save it here.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color:
                                      isLight ? Colors.black54 : Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
        ),
      ),
    );
  }
}
