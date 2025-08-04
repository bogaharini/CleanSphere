import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

class AwarenessScreenDetail extends StatefulWidget {
  final String title;
  final String details;
  final String video;

  const AwarenessScreenDetail({
    super.key,
    required this.title,
    required this.details,
    required this.video,
  });

  @override
  State<AwarenessScreenDetail> createState() => _AwarenessScreenDetailState();
}

class _AwarenessScreenDetailState extends State<AwarenessScreenDetail> {
  late VideoPlayerController _controller;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize the video controller
    _controller = VideoPlayerController.asset(widget.video)
      ..initialize().then((_) {
        setState(() {
          _isVideoInitialized = true;
        });
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[300],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.details,
                style: GoogleFonts.poppins(fontSize: 16), textAlign: TextAlign.justify),
            const SizedBox(height: 20),
            if (_isVideoInitialized)
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            else
              const Center(child: CircularProgressIndicator()),

            // Optional: Add play/pause button
            const SizedBox(height: 10),
            if (_isVideoInitialized)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
                    onPressed: () {
                      setState(() {
                        _controller.value.isPlaying ? _controller.pause() : _controller.play();
                      });
                    },
                  )
                ],
              ),
          ],
        ),
      ),
    );
  }
}
