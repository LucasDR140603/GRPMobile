import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/tockenservice.dart';
import 'package:provider/provider.dart';
import 'variables.dart';
import 'input.dart';
import 'package:dio/dio.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Login> {
  String user="";
  String clave="";
  String clave_repe="";
  String codigo="";
  Datos? datos;
  @override
  void initState() {
    super.initState();
    datos=context.read<Datos>();
  }
  void error_claves(){
    error(context,"Las contraseñas deben coincidir y tener 8 caracteres, una mayúscula, una minúsucula, un nº y un símbolo");
  }
  void enviar(){
    String u="";
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Enviar código a usuario:"),
        content:Input(label: "Nick o Email",onChanged: (s){u=s;},),
        actions: [TextButton(onPressed: (){codigo_recuperacion(u);Navigator.of(context).pop();}, child: Text("Enviar"))],
      );
    });
  }
  void codigo_recuperacion(String u)async{
    try{
      var recuperar=await api.post('Recuperar',data:{"user":u});
      var token=recuperar.data['token'];
      showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
          return AlertDialog(
            title: Text('CÓDIGO DE RECUPERACIÓN'),
            content: Column(mainAxisSize: MainAxisSize.min,children:[
              Text("Código enviado a ${recuperar.data['email']}"),
              Input(max: 4,tipo: TextInputType.number,onChanged: (s){codigo=s;},),
            ]),
            actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){Navigator.of(context).pop();comprobar_cod(token,codigo);}, child: Text("Enviar"))],
          );
        }
      );
    }
    catch(ex){
      print('ex $ex');
      error(context,'Usuario no encontrado');
    }
  }
  void comprobar_cod(String token,String codigo)async{
    String token_cambio="";
    try{
      var comprobar=await api.post('Comprobar',options:new Options(headers:{'Content-Type':'application/json','Authorization':'Bearer ${token}'}),data:{'codigo':codigo});
      token_cambio=comprobar.data['token'];
      showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text('Cambiar Contraseña'),
        content:Column(mainAxisSize: MainAxisSize.min,children: [
          Input(onChanged:(s){clave=s;},label: "Contraseña",obscure: true,),
          Input(onChanged:(s){clave_repe=s;},label: "Repetir contraseña",obscure: true,),
        ],),
        actions: [
          TextButton(onPressed: (){Navigator.of(context).pop();setState((){user="";clave="";clave_repe="";});}, child: Text("Cancelar")),
          TextButton(onPressed: (){if(clave==clave_repe && comprobar_clave(clave)){Navigator.of(context).pop();actualizar(token_cambio,clave);}else{error_claves();}}, child: Text("Guardar"))
          ],
      );
      });
    }
    catch(ex){
      error(context, 'Código incorrecto');
    }
  }
  void actualizar(token,clave)async{
    try{
      var nuevo=await api.post('CambiarClave',options:new Options(headers:{'Content-Type':'application/json','Authorization':'Bearer ${token}'}),data:{'clave':clave});
      await TokenService.saveToken(nuevo.data['token']);
      await TokenService.saveRefreshToken(nuevo.data['refreshToken']);
      api.post('Usuario').then((res)=>{
        datos!.setUsuario(res.data)
      });
    }
    catch(ex){
      error(context, 'Contraseña ya existente');
    }
  }
  @override
  Widget build(BuildContext context) {
    return column([
      Input(value: user,label: "Nick o email",onChanged: (s){user=s;},),
      Input(value: clave,label: "Contraseña",onChanged: (s){clave=s;},obscure: true,),
      TextButton(onPressed: (){datos!.login(user, clave, context);}, child: Text("Iniciar Sesión")),
      ElevatedButton(onPressed: (){enviar();}, child: Text("Contraseña olvidada"))
    ]);
  }
}