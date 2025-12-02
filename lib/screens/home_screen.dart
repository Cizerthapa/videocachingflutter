import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_cache_app/models/video_model.dart';
import 'package:video_cache_app/screens/video_player_screen.dart';
import 'package:video_cache_app/services/video_cache_service.dart';
import 'package:video_cache_app/services/video_repository.dart';
import 'package:video_cache_app/widgets/cache_info_card.dart';
import 'package:video_cache_app/widgets/video_card.dart';
import 'package:fluttertoast/fluttertoast.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late VideoCacheService _cacheService;
  List<VideoModel> _videos = [];
  bool _isLoading = true;
  Map<String, bool> _cachingVideos = {};

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    _cacheService = VideoCacheService();
    await _cacheService.initialize();
    await _loadVideos();
  }

  Future<void> _loadVideos() async {
    setState(() => _isLoading = true);

    try {
      final videos = await VideoRepository.getVideos();

      // Check which videos are cached
      final updatedVideos = await Future.wait(
        videos.map((video) async {
          final isCached = await _cacheService.isVideoCached(video.videoUrl);
          return video.copyWith(isCached: isCached);
        }),
      );

      setState(() {
        _videos = updatedVideos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showToast('Failed to load videos: $e');
    }
  }

  Future<void> _cacheVideo(VideoModel video) async {
    if (_cachingVideos[video.id] == true) return;

    setState(() {
      _cachingVideos[video.id] = true;
    });

    try {
      await _cacheService.cacheVideo(video.videoUrl);

      // Update video list
      final index = _videos.indexWhere((v) => v.id == video.id);
      if (index != -1) {
        setState(() {
          _videos[index] = video.copyWith(isCached: true);
        });
      }

      _showToast('Video cached successfully!');
    } catch (e) {
      _showToast('Failed to cache video: $e');
    } finally {
      setState(() {
        _cachingVideos.remove(video.id);
      });
    }
  }

  Future<void> _removeCachedVideo(VideoModel video) async {
    final cachedPath = await _cacheService.getCachedVideoPath(video.videoUrl);

    if (cachedPath != null) {
      try {
        final file = File(cachedPath);
        await file.delete();

        // Update video list
        final index = _videos.indexWhere((v) => v.id == video.id);
        if (index != -1) {
          setState(() {
            _videos[index] = video.copyWith(isCached: false);
          });
        }

        _showToast('Cached video removed!');
      } catch (e) {
        _showToast('Failed to remove cached video: $e');
      }
    }
  }

  Future<void> _clearAllCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Cache'),
        content: const Text(
          'Are you sure you want to clear all cached videos? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _cacheService.clearCache();

      // Update all videos to not cached
      setState(() {
        _videos = _videos
            .map((video) => video.copyWith(isCached: false))
            .toList();
      });

      _showToast('All cache cleared!');
    }
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black54,
      textColor: Colors.white,
    );
  }

  void _navigateToVideoPlayer(VideoModel video) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => VideoPlayerScreen(video: video)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Cache App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVideos,
            tooltip: 'Refresh Videos',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadVideos,
              child: ListView(
                children: [
                  // Cache Info Card
                  FutureBuilder(
                    future: Future.wait([
                      _cacheService.getCacheSize(),
                      _cacheService.getCachedVideoCount(),
                    ]),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final cacheSize = snapshot.data![0] as double;
                        final cachedCount = snapshot.data![1] as int;

                        return CacheInfoCard(
                          cacheSize: cacheSize,
                          cachedVideos: cachedCount,
                          onClearCache: _clearAllCache,
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // Video List
                  ..._videos.map((video) {
                    return VideoCard(
                      video: video,
                      isCached: video.isCached,
                      isCaching: _cachingVideos[video.id] == true,
                      onTap: () => _navigateToVideoPlayer(video),
                      onCacheTap: () {
                        if (video.isCached) {
                          _removeCachedVideo(video);
                        } else {
                          _cacheVideo(video);
                        }
                      },
                    );
                  }).toList(),
                ],
              ),
            ),
    );
  }
}
