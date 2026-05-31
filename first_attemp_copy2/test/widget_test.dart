import 'package:flutter_test/flutter_test.dart';

import 'package:first_attemp_copy2/models/crew_member.dart';

void main() {
  test('CrewMember.fromJson parses basic fields', () {
    final m = CrewMember.fromJson({
      'id': 'abc',
      'name': 'John Doe',
      'agency': 'NASA',
      'image': 'https://example.com/a.jpg',
      'status': 'active',
      'wikipedia': 'https://example.com/wiki',
      'launches': ['l1', 'l2'],
    });

    expect(m.id, 'abc');
    expect(m.name, 'John Doe');
    expect(m.agency, 'NASA');
    expect(m.status, 'active');
    expect(m.launchIds.length, 2);
  });
}
