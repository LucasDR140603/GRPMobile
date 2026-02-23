import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import 'tockenservice.dart';
import 'variables.dart';
class SocketService{
  static socket_io.Socket? _socket;
  static Future<String> _refreshToken() async{
    print("refrescando");
    final rt=TokenService.refreshToken;
    if (rt==null) return "ERROR";
    try{
      final res=await api.post('Refresh',data:{"refreshToken":rt});
      final token=res.data['token'];
      await TokenService.saveToken(token);
      return token;
    }catch(e){
      print("Error en el refrescado: $e");
      return "ERROR";
    }
  }
  static Future<void> connect() async{
    if(_socket!=null){
      print("Limpiando socket antiguo...");
      _socket!.clearListeners();
      _socket!.dispose();
      _socket = null;
    }
    final token=TokenService.token;
    if (token==null){
      return;
    }
    print("Conectando");
    _socket=socket_io.io(
      '${getHttp()}://${getUrl()}',
      socket_io.OptionBuilder()
        .setPath('/webapi/socket.io')
        .setTransports(['websocket'])
        .setAuth({"token":token})
        .disableAutoConnect()
        .build()
    );
    _socket!.on('error', (data)async{
      print('error ${data.toString()}');
      if(data.toString().contains("TOKEN_INVALIDO")){
        final newToken=await _refreshToken();
        if(newToken!="ERROR"){
          _socket!.auth={"token":newToken};
          _socket!.connect();
        }
      }
    });
    _socket!.onConnect((_) {
      print("Conectado al servidor: ${_socket!.id}");
    });
    _socket!.onConnectError((err)async{
      print("ERROR ${err.toString()}");
      if(err.toString().contains("TOKEN_INVALIDO")){
        final newToken=await _refreshToken();
        if(newToken!="ERROR"){
          _socket!.auth={"token":newToken};
          _socket!.connect();
        }
      }
    });
    _socket!.connect();
  }
  static socket_io.Socket? get socket=>_socket;
}