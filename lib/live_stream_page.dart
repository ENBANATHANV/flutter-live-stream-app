import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

const String appId = "d97ad8e375ee4f4499ef2ec123ceef2f";
const String token =
    "007eJxTYMg143ZZYcj2/GSM+5Yupk/G8xY881azO8Sucb/3pvtX/XoFhhRL88QUi1Rjc9PUVJM0ExNLy9Q0o9RkQyPj5FQgK01C6GZGQyAjg0JUFAsjAwSC+NwMJanFJc4ZiXl5qTkMDADHAyDF";
const String channelName = "testChannel";

class LiveStreamPage extends StatefulWidget {
  final bool isBroadcaster;
  const LiveStreamPage({super.key, required this.isBroadcaster});

  @override
  State<LiveStreamPage> createState() => _LiveStreamPageState();
}

class _LiveStreamPageState extends State<LiveStreamPage> {
  late final RtcEngine _engine;
  bool _engineReady = false;

  final TextEditingController _commandController = TextEditingController();
  List<String> _commands = [];
  final List<String> _bannedWords = ['noob', 'bot', 'like'];

  // Broadcaster controls
  bool _micOn = true;
  bool _videoPaused = false;

  @override
  void initState() {
    super.initState();
    _commandController.addListener(_censorInput);
    _initAgora();
  }

  Future<void> _initAgora() async {
    await [Permission.camera, Permission.microphone].request();

    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(appId: appId));

    _engine.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (connection, elapsed) {
        setState(() => _engineReady = true);
      },
    ));

    await _engine.enableVideo();

    await _engine.joinChannel(
      token: token,
      channelId: channelName,
      uid: 0,
      options: ChannelMediaOptions(
        clientRoleType: widget.isBroadcaster
            ? ClientRoleType.clientRoleBroadcaster
            : ClientRoleType.clientRoleAudience,
      ),
    );
  }

  @override
  void dispose() {
    _commandController.removeListener(_censorInput);
    _commandController.dispose();
    _engine.leaveChannel();
    _engine.release();
    super.dispose();
  }

  void _censorInput() {
    String text = _commandController.text;
    String censoredText = text;
    for (var word in _bannedWords) {
      censoredText = censoredText.replaceAll(
          RegExp('\\b$word\\b', caseSensitive: false),
          '*' * word.length);
    }
    if (censoredText != text) {
      final selection = _commandController.selection;
      _commandController.value = TextEditingValue(
        text: censoredText,
        selection: selection,
      );
    }
  }

  // Broadcaster controls
  void _toggleMic() async {
    setState(() => _micOn = !_micOn);
    await _engine.muteLocalAudioStream(!_micOn);
  }

  void _toggleVideo() async {
    setState(() => _videoPaused = !_videoPaused);
    if (_videoPaused) {
      await _engine.disableVideo();
    } else {
      await _engine.enableVideo();
    }
  }

  void _endStream() {
    _engine.leaveChannel();
    _engine.release();
    Navigator.pop(context);
  }

  Widget _buildVideoView() {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
          child: _videoPaused
              ? const Center(
                  child: Icon(
                  Icons.videocam_off,
                  color: Colors.white,
                  size: 64,
                ))
              : AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: _engine,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                ),
        ),
        if (widget.isBroadcaster)
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Mic button
                FloatingActionButton(
                  heroTag: "micBtn",
                  backgroundColor: Colors.blue,
                  onPressed: _toggleMic,
                  child: Icon(_micOn ? Icons.mic : Icons.mic_off,
                      color: Colors.white),
                ),
                const SizedBox(width: 20),
                // Pause button
                FloatingActionButton(
                  heroTag: "videoBtn",
                  backgroundColor: Colors.black,
                  onPressed: _toggleVideo,
                  child: Icon(
                      _videoPaused ? Icons.play_arrow : Icons.pause,
                      color: Colors.white),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCommandSection() {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(8),
      color: Colors.grey[100],
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _commands.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_commands[index]),
                  leading: const Icon(Icons.message, color: Colors.deepPurple),
                );
              },
            ),
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commandController,
                  decoration: InputDecoration(
                    hintText: "Type a message or command",
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  if (_commandController.text.isNotEmpty) {
                    setState(() {
                      _commands.add(_commandController.text);
                      _commandController.clear();
                    });
                  }
                },
                child: const Text("Send"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_engineReady) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(widget.isBroadcaster
            ? "You are Live"
            : "Watching Live Stream"),
        actions: [
          if (widget.isBroadcaster)
            IconButton(
              icon: const Icon(Icons.stop, color: Colors.white),
              onPressed: _endStream,
            ),
        ],
      ),
      body: Row(
        children: [
          Expanded(child: _buildVideoView()), // Left
          _buildCommandSection(), // Right
        ],
      ),
    );
  }
}
