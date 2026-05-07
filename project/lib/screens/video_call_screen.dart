// import 'package:agora_rtc_engine/agora_rtc_engine.dart'; // video call engine
// import 'package:flutter/material.dart'; // flutter ui
// import 'package:permission_handler/permission_handler.dart'; // handles permission of video and audio

// class VideoCallScreen extends StatefulWidget {
//   const VideoCallScreen({super.key});

//   @override
//   State<VideoCallScreen> createState() => _VideoCallScreenState();
// }

// class _VideoCallScreenState extends State<VideoCallScreen> {
//   RtcEngine? engine; // this var control camera , audio , connect to agora server

//   final String appId = "269a68420a8449a2a107dec4e060bdb4"; //app id of agora
//   final String channelName = "test"; // room name 
//   final String token = ""; //token (for testing )

//   bool loading = true;
//   bool joined = false;

//   @override
//   void initState() {
//     super.initState();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       initAgora();
//     }); // wait untill UI frame is built 
//   }

// Future<void> initAgora() async {
//   try {
//     await [Permission.microphone, Permission.camera].request(); // permission to enable microphone and camera

//     final engine = createAgoraRtcEngine(); //create video call engine 

//     await engine.initialize(
//       RtcEngineContext(appId: appId),
//     ); // connect app to agora

//     await engine.enableVideo(); // enable videp

//     // give Android time to stabilize UI thread
//     await Future.delayed(const Duration(milliseconds: 800));

//     setState(() {
//       this.engine = engine;
//     }); // UI knows engine is ready 

//     // DO NOT block UI thread
//     Future.microtask(() async {
//       await engine.startPreview(); // run camera

//       await engine.joinChannel(
//         token: token,
//         channelId: channelName,
//         uid: 0,
//         options: const ChannelMediaOptions(),
//       ); // shows camera screen is on
//     });

//   } catch (e) {
//     debugPrint("Agora error: $e");
//   }
// }

//   @override
//   void dispose() {
//     engine?.leaveChannel();
//     engine?.release();
//     super.dispose();
//   } // after ending 

//   @override
//   Widget build(BuildContext context) {
//     if (loading || engine == null) {
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(title: const Text("Video Call")),
//       body: Stack(
//         children: [
//           AgoraVideoView(
//             controller: VideoViewController(
//               rtcEngine: engine!,
//               canvas: const VideoCanvas(uid: 0),
//             ),
//           ),

//           Positioned(
//             bottom: 30,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context);
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                 ),
//                 child: const Text("End Call"),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }