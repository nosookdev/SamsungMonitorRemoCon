import 'package:flutter/material.dart';
import '../../data/repositories/remote_control_repository.dart';
import '../../data/models/samsung_device.dart';

class RemoteScreen extends StatefulWidget {
  final SamsungDevice device;

  const RemoteScreen({super.key, required this.device});

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  final _remoteRepo = RemoteControlRepository();

  @override
  void initState() {
    super.initState();
    _remoteRepo.connect(widget.device.ipAddress, "SamsungRemoteApp");
  }

  @override
  void dispose() {
    _remoteRepo.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: Text(widget.device.name),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Power Button
            _buildRemoteButton(
              icon: Icons.power_settings_new,
              color: Colors.red,
              keyName: "KEY_POWER",
              size: 80,
            ),
            const SizedBox(height: 40),

            // Volume & Channel
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildVolChControl("VOL"),
                _buildVolChControl("CH"),
              ],
            ),
            const SizedBox(height: 40),

            // Navigation Pad
            _buildNavPad(),
            const SizedBox(height: 40),

            // Shortcuts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildShortcutButton("Netflix", "KEY_NETFLIX", Colors.red),
                _buildShortcutButton("YouTube", "KEY_YOUTUBE", Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoteButton({
    required IconData icon,
    required Color color,
    required String keyName,
    double size = 60,
  }) {
    return InkWell(
      onTap: () => _remoteRepo.sendKey(keyName),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.grey[800],
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }

  Widget _buildVolChControl(String label) {
    return Column(
      children: [
        _buildRemoteButton(
          icon: Icons.add,
          color: Colors.white,
          keyName: "KEY_${label}UP",
          size: 50,
        ),
        const SizedBox(height: 10),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _buildRemoteButton(
          icon: Icons.remove,
          color: Colors.white,
          keyName: "KEY_${label}DOWN",
          size: 50,
        ),
      ],
    );
  }

  Widget _buildNavPad() {
    return Column(
      children: [
        _buildRemoteButton(icon: Icons.arrow_upward, color: Colors.white, keyName: "KEY_UP", size: 50),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildRemoteButton(icon: Icons.arrow_back, color: Colors.white, keyName: "KEY_LEFT", size: 50),
            const SizedBox(width: 10),
            _buildRemoteButton(icon: Icons.check_box_outline_blank, color: Colors.blue, keyName: "KEY_ENTER", size: 60),
            const SizedBox(width: 10),
            _buildRemoteButton(icon: Icons.arrow_forward, color: Colors.white, keyName: "KEY_RIGHT", size: 50),
          ],
        ),
        _buildRemoteButton(icon: Icons.arrow_downward, color: Colors.white, keyName: "KEY_DOWN", size: 50),
      ],
    );
  }

  Widget _buildShortcutButton(String label, String keyName, Color color) {
    return ElevatedButton(
      onPressed: () => _remoteRepo.sendKey(keyName),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[800],
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      child: Text(label),
    );
  }
}
