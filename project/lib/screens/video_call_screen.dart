import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen({super.key});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  RtcEngine? _engine;

  final String appId = "269a68420a8449a2a107dec4e060bdb4";
  final String channelName = "test";
  final String token = "";

  bool _isJoined = false;
  bool _isLoading = true;

  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _initAgora();
  }

  Future<void> _initAgora() async {
    try {
      await [Permission.camera, Permission.microphone].request();

      final engine = createAgoraRtcEngine();

      await engine.initialize(
        RtcEngineContext(appId: appId),
      );

      await engine.enableVideo();

      // SAFE event handling
      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            if (_disposed) return;
            if (!mounted) return;

            setState(() {
              _isJoined = true;
            });
          },
        ),
      );

      await engine.startPreview();

      // IMPORTANT: assign BEFORE joinChannel (prevents race condition)
      _engine = engine;

      await engine.joinChannel(
        token: token,
        channelId: channelName,
        uid: 0,
        options: const ChannelMediaOptions(
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
        ),
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Agora init error: $e");
    }
  }

  Future<void> _leaveCall() async {
    try {
      await _engine?.leaveChannel();
      await _engine?.release();
    } catch (e) {
      debugPrint("Leave call error: $e");
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _engine?.leaveChannel();
    _engine?.release();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _engine == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isJoined ? "In Call" : "Connecting..."),
        backgroundColor: Colors.blue,
      ),

      body: Stack(
        children: [
          AgoraVideoView(
            controller: VideoViewController(
              rtcEngine: _engine!,
              canvas: const VideoCanvas(uid: 0),
            ),
          ),

          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton(
                onPressed: _leaveCall,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                child: const Text("End Call"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}