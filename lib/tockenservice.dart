import 'package:shared_preferences/shared_preferences.dart';
class TokenService {
  static String? _token;
  static String? _refreshToken;
  static Future<void> init() async{
    final prefs=await SharedPreferences.getInstance();
    _token=prefs.getString('token');
    _refreshToken=prefs.getString('refreshToken');
    if (_refreshToken==null){
      print('sin sesión');
    }
  }
  static Future<void> saveToken(String newToken) async{
    final prefs=await SharedPreferences.getInstance();
    await prefs.setString('token',newToken);
    _token=newToken;
  }
  static Future<void> saveRefreshToken(String newToken) async{
    final prefs=await SharedPreferences.getInstance();
    await prefs.setString('refreshToken',newToken);
    _refreshToken=newToken;
  }
  static Future<void> clear() async{
    final prefs=await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('refreshToken');
    _token=null;
    _refreshToken=null;
  }
  static String? get token=>_token;
  static String? get refreshToken=>_refreshToken;
}