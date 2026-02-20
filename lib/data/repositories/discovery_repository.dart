import 'dart:async';
import 'package:upnp_client/upnp_client.dart';
import '../models/samsung_device.dart';

class DiscoveryRepository {
  final _devicesController = StreamController<List<SamsungDevice>>.broadcast();
  Stream<List<SamsungDevice>> get devicesStream => _devicesController.stream;

  final List<SamsungDevice> _discoveredDevices = [];

  Future<void> startDiscovery() async {
    _discoveredDevices.clear();
    _devicesController.add([]);

    final client = UPnPClient();
    
    // M-SEARCH for Samsung devices (DIAL or Samsung Specific)
    // Samsung Smart TVs often respond to 'urn:dial-multiscreen-org:service:dial:1'
    try {
      final devices = await client.discoverDevices(
        timeout: const Duration(seconds: 5),
      );

      for (var device in devices) {
        if (device.modelName?.contains('Samsung') == true || 
            device.friendlyName?.contains('Samsung') == true) {
          
          final samsungDevice = SamsungDevice(
            id: device.uuid ?? device.urlBase ?? '',
            name: device.friendlyName ?? 'Samsung TV',
            ipAddress: Uri.parse(device.urlBase ?? '').host,
            modelName: device.modelName ?? 'Smart TV',
          );

          if (!_discoveredDevices.any((d) => d.id == samsungDevice.id)) {
            _discoveredDevices.add(samsungDevice);
            _devicesController.add(List.from(_discoveredDevices));
          }
        }
      }
    } catch (e) {
      print('Discovery error: $e');
    }
  }

  void dispose() {
    _devicesController.close();
  }
}
