import 'tockenservice.dart';
import 'package:dio/dio.dart';
import 'variables.dart';
class MyInterceptor extends Interceptor{
  final Dio _dio=Dio(BaseOptions(baseUrl: getUrlApi(),connectTimeout: Duration(seconds: 15),receiveTimeout: Duration(seconds:15)));
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if(options.data.runtimeType!=FormData){
      options.headers['Content-Type']='application/json';
    }
    if (TokenService.token!=null){
      options.headers['Authorization']='Bearer ${TokenService.token}';
    }
    return handler.next(options);
  }
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }
  @override
  void onError(DioException err, ErrorInterceptorHandler handler)async{
    print(err.toString());
    if (err.response==null || err.response?.statusCode!=401 || TokenService.refreshToken==null){
      return handler.next(err);
    }
    try{
      final res=await _dio.post(
        "Refresh",
        data:{
          "refreshToken":TokenService.refreshToken
        }
      );
      final newToken=res.data['token'];
      await TokenService.saveToken(newToken);
      final RequestOptions requestOptions=err.requestOptions;
      requestOptions.headers['Authorization']='Bearer $newToken';
      if (requestOptions.data is FormData) {
        requestOptions.data = requestOptions.data.clone();
      }
      final retryResponse=await _dio.fetch(requestOptions);
      return handler.resolve(retryResponse);
    }
    catch(e){
      return handler.next(err);
    }
  }
  FormData cloneFormData(FormData data) {
    final newFormData = FormData();
    for (var field in data.fields) {
      newFormData.fields.add(MapEntry(field.key, field.value));
    }
    for (var file in data.files) {
      newFormData.files.add(MapEntry(file.key, file.value));
    }
    return newFormData;
  }
}