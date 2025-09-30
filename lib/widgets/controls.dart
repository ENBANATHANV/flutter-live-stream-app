import 'package:flutter/material.dart';

class Controls extends StatelessWidget {
  final bool muted;
  final bool cameraOff;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleCamera;
  final VoidCallback onSwitchCamera;
  final VoidCallback onEnd;

  const Controls({
    super.key,
    required this.muted,
    required this.cameraOff,
    required this.onToggleMute,
    required this.onToggleCamera,
    required this.onSwitchCamera,
    required this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(muted ? Icons.mic_off : Icons.mic, color: Colors.white),
            onPressed: onToggleMute,
          ),
          IconButton(
            icon: Icon(cameraOff ? Icons.videocam_off : Icons.videocam,
                color: Colors.white),
            onPressed: onToggleCamera,
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch, color: Colors.white),
            onPressed: onSwitchCamera,
          ),
          IconButton(
            icon: const Icon(Icons.call_end, color: Colors.red),
            onPressed: onEnd,
          ),
        ],
      ),
    );
  }
}
