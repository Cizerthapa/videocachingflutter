import 'package:flutter/material.dart';
import 'package:line_icons/line_icons.dart';
import 'package:percent_indicator/percent_indicator.dart';

class CacheInfoCard extends StatelessWidget {
  final double cacheSize;
  final int cachedVideos;
  final VoidCallback onClearCache;
  final double maxCacheSize;

  const CacheInfoCard({
    super.key,
    required this.cacheSize,
    required this.cachedVideos,
    required this.onClearCache,
    this.maxCacheSize = 500, // 500 MB default
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (cacheSize / maxCacheSize).clamp(0.0, 1.0);

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      LineIcons.hdd,
                      color: Theme.of(context).primaryColor,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Video Cache',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: onClearCache,
                  icon: Icon(LineIcons.trash, color: Colors.red),
                  tooltip: 'Clear All Cache',
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Progress indicator
            LinearPercentIndicator(
              animation: true,
              lineHeight: 20,
              animationDuration: 1000,
              percent: percentage,
              center: Text(
                '${cacheSize.toStringAsFixed(1)} MB / ${maxCacheSize} MB',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              barRadius: const Radius.circular(10),
              progressColor: _getProgressColor(percentage),
              backgroundColor: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            // Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  icon: LineIcons.video,
                  label: 'Cached Videos',
                  value: cachedVideos.toString(),
                ),
                _buildStatItem(
                  icon: LineIcons.hdd,
                  label: 'Cache Size',
                  value: '${cacheSize.toStringAsFixed(1)} MB',
                ),
                _buildStatItem(
                  icon: LineIcons.percentage,
                  label: 'Usage',
                  value: '${(percentage * 100).toStringAsFixed(1)}%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage < 0.5) return Colors.green;
    if (percentage < 0.8) return Colors.orange;
    return Colors.red;
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.blue),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}
