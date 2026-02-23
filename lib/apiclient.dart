import 'package:dio/dio.dart';
import 'package:grp/interceptor.dart';
import 'package:grp/variables.dart';
class ApiClient{
  static final ApiClient _instance=ApiClient._internal();
  late Dio dio;
  factory ApiClient(){
    return _instance;
  }
  ApiClient._internal(){
    dio=Dio(
      BaseOptions(
        baseUrl: getUrlApi(),
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
    dio.interceptors.add(MyInterceptor());
  }
}