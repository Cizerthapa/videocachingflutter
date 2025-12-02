import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:video_cache_app/services/video_cache_service.dart';

class CachedVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String? title;
  final bool autoPlay;
  final bool looping;

  const CachedVideoPlayer({
    super.key,
    required this.videoUrl,
    this.title,
    this.autoPlay = false,
    this.looping = false,
  });

  @override
  State<CachedVideoPlayer> createState() => _CachedVideoPlayerState();
}

class _CachedVideoPlayerState extends State<CachedVideoPlayer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  final VideoCacheService _cacheService = VideoCacheService();
  bool _isLoading = true;
  bool _isCached = false;
  String? _cachedPath;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      // Check if video is cached
      _isCached = await _cacheService.isVideoCached(widget.videoUrl);
      _cachedPath = await _cacheService.getCachedVideoPath(widget.videoUrl);

      if (_isCached && _cachedPath != null) {
        // Play from cache
        _videoPlayerController = VideoPlayerController.file(File(_cachedPath!));
      } else {
        // Stream from network
        _videoPlayerController = VideoPlayerController.network(widget.videoUrl);
      }

      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: widget.autoPlay,
        looping: widget.looping,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: Colors.blue,
          handleColor: Colors.blue,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.grey.shade400,
        ),
        placeholder: Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.blue),
                SizedBox(height: 10),
                Text(
                  _isCached
                      ? 'Loading from cache...'
                      : 'Loading from network...',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        autoInitialize: true,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              errorMessage,
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      );

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint('Error initializing player: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Cache indicator
        Container(
          color: _isCached ? Colors.green.shade50 : Colors.blue.shade50,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _isCached ? Icons.download_done : Icons.cloud_download,
                    color: _isCached ? Colors.green : Colors.blue,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isCached ? 'Playing from cache' : 'Streaming from network',
                    style: TextStyle(
                      color: _isCached ? Colors.green : Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (!_isCached)
                IconButton(
                  icon: const Icon(Icons.download, size: 20),
                  onPressed: _cacheCurrentVideo,
                  tooltip: 'Cache this video',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
        ),

        // Video player
        AspectRatio(
          aspectRatio: 16 / 9,
          child: _isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.blue))
              : _chewieController != null
              ? Chewie(controller: _chewieController!)
              : Center(
                  child: Text(
                    'Failed to load video',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _cacheCurrentVideo() async {
    try {
      // Show caching dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Caching Video'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.blue),
              const SizedBox(height: 16),
              const Text('Downloading video for offline viewing...'),
            ],
          ),
        ),
      );

      // Cache the video
      await _cacheService.cacheVideo(widget.videoUrl);

      // Close dialog
      if (mounted) Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Video cached successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Update UI
      setState(() {
        _isCached = true;
      });

      // Reinitialize with cached version
      await _videoPlayerController.dispose();
      if (_chewieController != null) {
        _chewieController!.dispose();
      }
      await _initializePlayer();
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to cache video: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }
}
