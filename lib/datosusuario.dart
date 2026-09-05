import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/socket.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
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
  String clave="";
  String clave_repe="";
  Datos? d;
  double imgsize=150;
  XFile? foto;
  List<String> opciones_perfil=['Cámara','Galería'];
  @override
  void initState() {
    super.initState();
    d=context.read<Datos>();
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
      "foto":multipartfile
    });
    await api.put('usuarios/perfil',data: formData);
  }
  void editar(List<String> campos,String titulo)async{
    showDialog(barrierDismissible: false,context: context, builder: (context){
      var d=context.read<Datos>();
      List<String> valores=List.from(campos.map((x)=>d.usuario[x.toLowerCase()]));
      var t=campos.map((x)=>x.toLowerCase()).contains('telefono');
      return AlertDialog(
        title: Text('Editar $titulo'),
        content: t?IntlPhoneField(style: TextStyle(color: gold),cursorColor: gold,decoration: InputDecoration(labelText: 'Nº',enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: lightgold)
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: gold)
        ),),initialValue: valores[0],onChanged: (phone) {
          valores[0]=phone.completeNumber;
        },):column(List.from(campos.map((x)=>Input(label: x,tipo: x.toLowerCase()=='email'?TextInputType.emailAddress:TextInputType.name,value: valores[campos.indexOf(x)],onChanged: (s){valores[campos.indexOf(x)]=s;},)))),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text('Cancelar')),TextButton(onPressed: ()async{
          if (t && !comprobar_telefono(valores[0])){
            error(context,'Teléfono incorrecto');
          }
          else{
            try{
              for (String campo in campos){
                await api.put('usuarios/${campo.toLowerCase()}',data:{'valor':valores[campos.indexOf(campo)]});
              }
              Navigator.of(context).pop();
            }
            catch(e){
              error(context,'$titulo repetido');
            }
          }
        },child: Text('Confirmar'),)],
      );
    });
  }
  void cambiar_clave()async{
    showDialog(context:context,builder:(context){
      return AlertDialog(
        title: Text('Cambiar Contraseña'),
        content:column([
          Input(value: clave,label: "Contraseña",obscure: true,onChanged: (s){clave=s;},),
          Input(value: clave_repe,label: "Repetir Contraseña",obscure: true,onChanged: (s){clave_repe=s;},),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text('Cancelar')),TextButton(onPressed: ()async{
          try{
            if (!comprobar_clave(clave)){
              error(context,"La contraseña debe tener como mínimo 8 caracteres, una mayúscula, una minúscula, un nº y un símbolo");
            }
            else if (clave!=clave_repe){
              error(context,"Las contraseñas no coinciden");
            }
            else{
              await api.put('usuarios/clave',data: {'valor':clave});
              Navigator.of(context).pop();
            }
          }
          catch(e){
            error(context,'Contraseña repetida');
          }
        },child: Text('Confirmar'),)],
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    dynamic usuario=datos.usuario;
    return column(pv:15,ph:15,mv:15,mh:15,fondo:dark,[
      Center(child:ClipRRect(borderRadius: BorderRadius.circular(2000),child:Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: show,
          child: Container(padding: EdgeInsets.all(10),child:ClipRRect(borderRadius: BorderRadius.circular(2000),child:Image.network('${getUrlApi()}perfiles/${usuario['perfil'] ?? 'default.png'}',width: imgsize,height: imgsize,fit: BoxFit.cover,)),
        )),
      ))),
      ListTile(title: Text(datos.usuario['nick']),trailing: Icon(Icons.edit),onTap:(){editar(['Nick'],'Nick');},),
      ListTile(title: Text('${datos.usuario['nombre']} ${datos.usuario['apellido1']} ${datos.usuario['apellido2']}'),trailing: Icon(Icons.edit),onTap: (){editar(['Nombre','Apellido1','Apellido2'],'Nombre completo');},),
      ListTile(leading: Icon(Icons.email),title: Text(datos.usuario['email']),trailing: Icon(Icons.edit),onTap: (){editar(['Email'],'Email');},),
      ListTile(leading: Icon(Icons.phone),title: Text(datos.usuario['telefono']),trailing: Icon(Icons.edit),onTap: (){editar(['Telefono'],'Teléfono');},),
      Row(mainAxisSize: MainAxisSize.min,spacing: 10,children:[Icon(Icons.verified),Text('Administrador: ${usuario['administrador']?'Sí':'No'}',textScaler: TextScaler.linear(1))],),
      ElevatedButton(child: Text('Cambiar Contraseña'),onPressed: (){cambiar_clave();},),
    ]);
  }
}