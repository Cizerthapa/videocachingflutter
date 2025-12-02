import 'package:video_cache_app/models/video_model.dart';

class VideoRepository {
  static final List<VideoModel> sampleVideos = [
    VideoModel(
      id: '1',
      title: 'Nature Documentary',
      description: 'Beautiful nature footage from around the world',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4',
      thumbnailUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerJoyrides.jpg',
      duration: const Duration(seconds: 15),
    ),
    VideoModel(
      id: '2',
      title: 'Big Buck Bunny',
      description: 'The first Blender Open Movie from 2008',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      thumbnailUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg',
      duration: const Duration(seconds: 596),
    ),
    VideoModel(
      id: '3',
      title: 'Elephant Dream',
      description: 'The first Blender Open Movie from 2006',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      thumbnailUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ElephantsDream.jpg',
      duration: const Duration(seconds: 653),
    ),
    VideoModel(
      id: '4',
      title: 'For Bigger Blazes',
      description: 'HBO Now commercial in 4K',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      thumbnailUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerBlazes.jpg',
      duration: const Duration(seconds: 15),
    ),
    VideoModel(
      id: '5',
      title: 'For Bigger Escapes',
      description: 'Google Play commercial',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
      thumbnailUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerEscapes.jpg',
      duration: const Duration(seconds: 15),
    ),
    VideoModel(
      id: '6',
      title: 'For Bigger Fun',
      description: 'Exploring fun activities',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
      thumbnailUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerFun.jpg',
      duration: const Duration(seconds: 60),
    ),
  ];

  static Future<List<VideoModel>> getVideos() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    return sampleVideos;
  }
}
