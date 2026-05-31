import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'bloc/crew_cubit.dart';
import 'data/crew_repository.dart';
import 'data/local_cache.dart';
import 'data/spacex_api_client.dart';
import 'screens/crew_home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final box = await Hive.openBox<dynamic>(LocalCache.boxName);
  final cache = LocalCache(box);

  final api = SpaceXApiClient();
  final repository = CrewRepository(api);

  runApp(
    MyApp(
      repository: repository,
      cache: cache,
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.repository,
    required this.cache,
  });

  final CrewRepository repository;
  final LocalCache cache;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CrewCubit(
        repository: repository,
        cache: cache,
      )..init(),
      child: MaterialApp(
        title: 'Lab 15 — Network',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: const CrewHomePage(),
      ),
    );
  }
}
