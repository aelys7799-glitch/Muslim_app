import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoPlayerOnlinePage extends StatefulWidget {
  final String videoId;
  const VideoPlayerOnlinePage({super.key, required this.videoId});

  @override
  State<VideoPlayerOnlinePage> createState() => _VideoPlayerOnlinePageState();
}

class _VideoPlayerOnlinePageState extends State<VideoPlayerOnlinePage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: true,
        isLive: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Colors.redAccent,
      ),
      builder: (context, player) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Lecture en ligne'),
            centerTitle: true,
            backgroundColor: Colors.redAccent,
          ),
          body: Column(
            children: [
              player,
              const SizedBox(height: 10),
              const Text(
                "Lecture en streaming depuis YouTube",
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
