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
      final res=await api.post('refresh',data:{"refreshToken":rt});
      final token=res.data['token'];
      await TokenService.saveToken(token);
      return token;
    }catch(e){
      print("Error en el refrescado: $e");
      return "ERROR";
    }
  }
  static Future<void> connect() async{
    print('iniciando conexion');
    if(_socket!=null){
      print("Limpiando socket antiguo...");
      _socket!.clearListeners();
      _socket!.disconnect();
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
        .enableForceNew()
        .build()
    );
    _socket!.onConnect((_) {
      print("Conectado al servidor: ${_socket!.id} - HashCode: ${_socket!.hashCode}");
      print(_socket!.io.engine?.transport?.name);
    });
    _socket!.onError((err){
      print('error ${err.toString()}');
    });
    _socket!.onConnectError((err)async{
      print("ERROR ${err.toString()}");
      if(["TOKEN_INVÁLIDO","TOKEN_EXPIRED"].contains(err['message'])){
        final newToken=await _refreshToken();
        if(newToken!="ERROR"){
          _socket!.auth={"token":newToken};
          _socket!.connect();
        }
      }
    });
    _socket!.onDisconnect((reason) {
      print("DISCONNECT: $reason");
    });
    _socket!.connect();
  }
  static socket_io.Socket? get socket=>_socket;
}