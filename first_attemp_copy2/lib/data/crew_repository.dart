import '../models/crew_member.dart';
import 'spacex_api_client.dart';

class CrewRepository {
  CrewRepository(this._api);

  final SpaceXApiClient _api;

  Future<List<CrewMember>> fetchCrew() async {
    final raw = await _api.fetchCrewRaw();
    return raw
        .whereType<Map>()
        .map((m) => CrewMember.fromJson(Map<String, dynamic>.from(m)))
        .where((m) => m.id.isNotEmpty && m.name.isNotEmpty)
        .toList(growable: false);
  }
}


