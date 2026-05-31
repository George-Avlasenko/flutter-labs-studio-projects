import 'package:dio/dio.dart';

class SpaceXApiClient {
  SpaceXApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.spacexdata.com/v4',
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 12),
              ),
            );

  final Dio _dio;

  Future<List<dynamic>> fetchCrewRaw() async {
    final res = await _dio.get<dynamic>('/crew');
    final data = res.data;
    if (data is List) return data;
    return const <dynamic>[];
  }
}


