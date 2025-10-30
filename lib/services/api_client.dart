import 'package:dio/dio.dart';
/*import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';*/
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  final Dio dio = Dio(BaseOptions(baseUrl: "${dotenv.env['BACKEND_BASE_URL']}/api"));

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          /*final user = FirebaseAuth.instance.currentUser;
          final idToken = await user?.getIdToken();
          final appCheckToken = await FirebaseAppCheck.instance.getToken();

          if (idToken != null) {
            options.headers['Authorization'] = 'Bearer $idToken';
          }
          if (appCheckToken != null) {
            options.headers['X-Firebase-AppCheck'] = appCheckToken;
          }*/
          handler.next(options);
        },
        onError: (e, handler) => handler.next(e),
        onResponse: (r, handler) => handler.next(r),
      ),
    );
  }
}
