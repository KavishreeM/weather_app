import 'package:flutter/material.dart';

class VerticalSunWidget extends StatelessWidget {
  final double height;

  const VerticalSunWidget({super.key, this.height = 200});

  double _calculatePosition() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day, 4);
    final end = DateTime(now.year, now.month, now.day, 22);

    final total = end.difference(start).inMinutes.toDouble();
    final current = now.difference(start).inMinutes.toDouble();

    double progress = current / total;

    if (progress < 0) progress = 0;
    if (progress > 1) progress = 1;

    return progress;
  }

  @override
  Widget build(BuildContext context) {
    final progress = _calculatePosition();
    final sunY = progress * height;

    return SizedBox(
      width: 60,
      height: height,

      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFA7E0FF), Color(0xFF0066A6)],
              ),
            ),
          ),

          Positioned(
            top: 4,
            left: 4,
            child: Row(
              children: const [
                Icon(Icons.wb_sunny_outlined, size: 16, color: Colors.white),
                SizedBox(width: 4),
                Text(
                  "4 AM",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 4,
            left: 4,
            child: Row(
              children: const [
                Icon(Icons.nights_stay_outlined, size: 16, color: Colors.white),
                SizedBox(width: 4),
                Text(
                  "10 PM",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),

          Positioned(
            left: 30,
            top: 20,
            bottom: 20,
            child: Column(
              children: [
                const Icon(Icons.circle, size: 6, color: Colors.white),
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const Icon(Icons.circle, size: 6, color: Colors.white),
              ],
            ),
          ),

          Positioned(
            top: sunY - 12,
            left: 18,
            child: const Icon(Icons.wb_sunny, size: 26, color: Colors.yellow),
          ),
        ],
      ),
    );
  }
}
