import 'package:equatable/equatable.dart';

class CrewMember extends Equatable {
  const CrewMember({
    required this.id,
    required this.name,
    required this.agency,
    required this.imageUrl,
    required this.status,
    required this.wikipediaUrl,
    required this.launchIds,
  });

  final String id;
  final String name;
  final String agency;
  final String imageUrl;
  final String status;
  final String wikipediaUrl;
  final List<String> launchIds;

  factory CrewMember.fromJson(Map<String, dynamic> json) {
    return CrewMember(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      agency: (json['agency'] ?? '').toString(),
      imageUrl: (json['image'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      wikipediaUrl: (json['wikipedia'] ?? '').toString(),
      launchIds: (json['launches'] is List)
          ? (json['launches'] as List).map((e) => e.toString()).toList()
          : const <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'agency': agency,
      'image': imageUrl,
      'status': status,
      'wikipedia': wikipediaUrl,
      'launches': launchIds,
    };
  }

  @override
  List<Object?> get props => [id, name, agency, imageUrl, status, wikipediaUrl, launchIds];
}


