import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/crew_member.dart';

class LocalCache {
  LocalCache(this._box);

  static const String boxName = 'lab15_cache';
  static const String favoritesMembersKey = 'favorite_members_json';
  static const String favoritesIdsLegacyKey = 'favorite_ids';

  final Box<dynamic> _box;

  List<CrewMember> loadFavorites() {
    final raw = _box.get(favoritesMembersKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! List) return const <CrewMember>[];
        return decoded
            .whereType<Map>()
            .map((m) => CrewMember.fromJson(Map<String, dynamic>.from(m)))
            .where((m) => m.id.isNotEmpty && m.name.isNotEmpty)
            .toList(growable: false);
      } catch (_) {
        return const <CrewMember>[];
      }
    }
    return const <CrewMember>[];
  }

  Future<void> saveFavorites(List<CrewMember> favorites) async {
    final jsonList = favorites.map((c) => c.toJson()).toList(growable: false);
    await _box.put(favoritesMembersKey, jsonEncode(jsonList));
  }

  Set<String> loadFavoriteIds() {
    final favMembers = loadFavorites();
    if (favMembers.isNotEmpty) {
      return favMembers.map((m) => m.id).toSet();
    }

    final raw = _box.get(favoritesIdsLegacyKey);
    if (raw is List) return raw.map((e) => e.toString()).toSet();
    return <String>{};
  }
}


