import 'package:flutter/material.dart';
import '../../data/repositories/discovery_repository.dart';
import '../../data/models/samsung_device.dart';
import 'remote_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _discoveryRepo = DiscoveryRepository();
  bool _isSearching = false;

  void _startDiscovery() async {
    setState(() => _isSearching = true);
    await _discoveryRepo.startDiscovery();
    setState(() => _isSearching = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Samsung Remote")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _isSearching ? null : _startDiscovery,
              icon: _isSearching ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search),
              label: Text(_isSearching ? "Searching..." : "Search Devices"),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<SamsungDevice>>(
              stream: _discoveryRepo.devicesStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No devices found."));
                }
                return ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    final device = snapshot.data![index];
                    return ListTile(
                      leading: const Icon(Icons.tv),
                      title: Text(device.name),
                      subtitle: Text(device.ipAddress),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => RemoteScreen(device: device)),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
