import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Api {
  late Dio dio;
  Api._internal() {
    final baseUrl = dotenv.env['API_URL'] ?? 'http://10.0.2.2:3000';
    dio = Dio(BaseOptions(baseUrl: baseUrl));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    }));
  }

  static final Api _instance = Api._internal();
  factory Api() => _instance;

  Future<Response> post(String path, Map<String, dynamic> data) => dio.post(path, data: data);
  Future<Response> get(String path) => dio.get(path);
  Future<Response> patch(String path, Map<String, dynamic> data) => dio.patch(path, data: data);
}
