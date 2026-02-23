import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/socket.dart';
import 'package:provider/provider.dart';
import 'variables.dart';
import 'input.dart';
import 'package:image_picker/image_picker.dart';
class DatosUsuario extends StatefulWidget {
  const DatosUsuario({super.key});

  @override
  State<DatosUsuario> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<DatosUsuario> {
  String nombre="";
  String apellido1="";
  String apellido2="";
  String nick="";
  String clave="";
  String clave_repe="";
  String email="";
  String telefono="";
  Datos? d;
  double imgsize=100;
  XFile? foto;
  List<String> opciones_perfil=['Cámara','Galería'];
  @override
  void initState() {
    super.initState();
    d=context.read<Datos>();
    setState((){
      nombre=d!.usuario['nombre'];
      apellido1=d!.usuario['apellido1'];
      apellido2=d!.usuario['apellido2'];
      nick=d!.usuario['nick'];
      email=d!.usuario['email'];
      telefono=d!.usuario['telefono'];
    });
  }
  void show(){
    showDialog(context: context, builder:(BuildContext context){
      return AlertDialog(
        title: Text('Opciones de cambio de perfil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children:List.from(opciones_perfil.map((x)=>RadioMenuButton(value: x, groupValue: '', onChanged: (val){Navigator.of(context).pop();photo(val!);}, child: Text(x))))
        ),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cerrar"))],
      );
    });
  }
  void photo(String val)async{
    await SocketService.socket?.close();
    foto=await ImagePicker().pickImage(source: val==opciones_perfil[0]?ImageSource.camera:ImageSource.gallery);
    await SocketService.socket?.open();
    if (foto==null) return;
    final multipartfile=await MultipartFile.fromFile(foto!.path,filename: foto!.name);
    final formData=FormData.fromMap({
      "imagen":multipartfile
    });
    await api.put('Usuarios/${d!.usuario['id']}/Perfil',data: formData);
  }
  void editarNick()async{
    showDialog(context: context, builder: (context){
      nick=context.read<Datos>().usuario['nick'];
      return AlertDialog(
        title: Text('Editar Nick'),
        content: Input(value: nick,onChanged: (s){nick=s;},),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text('Cancelar')),TextButton(onPressed: ()async{
          Map<String,dynamic> usuario=context.read<Datos>().usuario;
          usuario.remove('perfil');
          try{
            await api.put('Usuarios',data:{...usuario,'nick':nick});
            Navigator.of(context).pop();
          }
          catch(e){
            error(context,'Nick repetido');
          }
        },child: Text('Confirmar'),)],
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    dynamic usuario=datos.usuario;
    return Center(child:column(pv:15,ph:15,mv:15,mh:15,fondo:dark,[
      Center(child:ClipRRect(borderRadius: BorderRadius.circular(2000),child:Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: show,
          child: Container(padding: EdgeInsets.all(10),child:ClipRRect(borderRadius: BorderRadius.circular(2000),child:usuario['perfil']==null?Image.asset("assets/img/ic_user.png",width: imgsize,fit: BoxFit.cover,):Image.memory(width: imgsize,height: imgsize,fit:BoxFit.fill,base64Decode(usuario['perfil'])),
        )),
      )))),
      //ListTile(title: Text(datos.usuario['nick']),trailing: Icon(Icons.edit),onTap: editarNick,),
      //ListTile(title: Text('${datos.usuario['nombre']} ${datos.usuario['apellido1']} ${datos.usuario['apellido2']}'),trailing: Icon(Icons.edit),onTap: (){},),
      //ListTile(leading: Icon(Icons.email),title: Text(datos.usuario['email']),trailing: Icon(Icons.edit),onTap: (){},),
      //ListTile(leading: Icon(Icons.phone),title: Text(datos.usuario['telefono']),trailing: Icon(Icons.edit),onTap: (){},),
      //ElevatedButton(child: Text('Cambiar contraseña'),onPressed: (){},),
      Input(value: nombre,label: "Nombre",onChanged: (s){nombre=s;},),
      Input(value: apellido1,label: "1º Apellido",onChanged: (s){apellido1=s;},),
      Input(value: apellido2,label: "2º Apellido",onChanged: (s){apellido2=s;},),
      Input(value: nick,label: "Nick",onChanged: (s){nick=s;},),
      Input(value: clave,label: "Contraseña",obscure: true,onChanged: (s){clave=s;},),
      Input(value: clave_repe,label: "Repetir Contraseña",obscure: true,onChanged: (s){clave_repe=s;},),
      Input(value: email,label: "Email",tipo: TextInputType.emailAddress,onChanged: (s){email=s;},),
      Input(value: telefono,label: "Teléfono",tipo: TextInputType.phone, max:9,onChanged: (s){telefono=s;},),
      Row(mainAxisSize: MainAxisSize.min,spacing: 10,children:[Icon(Icons.verified),Text('Administrador: ${usuario['administrador']?'Sí':'No'}',textScaler: TextScaler.linear(1))],),
      TextButton(onPressed: (){datos.registrar(context, nombre, apellido1, apellido2, nick, clave, clave_repe, email, telefono,actualizacion: true);}, child: Text("Guardar cambios"))
    ]));
  }
}