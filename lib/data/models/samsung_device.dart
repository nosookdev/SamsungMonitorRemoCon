import 'package:equatable/equatable.dart';

class SamsungDevice extends Equatable {
  final String id;
  final String name;
  final String ipAddress;
  final String modelName;
  final String? token;

  const SamsungDevice({
    required this.id,
    required this.name,
    required this.ipAddress,
    required this.modelName,
    this.token,
  });

  SamsungDevice copyWith({
    String? id,
    String? name,
    String? ipAddress,
    String? modelName,
    String? token,
  }) {
    return SamsungDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      ipAddress: ipAddress ?? this.ipAddress,
      modelName: modelName ?? this.modelName,
      token: token ?? this.token,
    );
  }

  @override
  List<Object?> get props => [id, name, ipAddress, modelName, token];
}
