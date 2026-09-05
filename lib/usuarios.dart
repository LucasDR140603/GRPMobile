import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/item.dart';
import 'package:grp/variables.dart';
import 'package:provider/provider.dart';

class Usuarios extends StatefulWidget {
  const Usuarios({super.key});

  @override
  State<Usuarios> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Usuarios> {
  List<dynamic> usuarios=[];
  List<GlobalKey<ItemState>> keys=[];
  ValueNotifier<dynamic> u=ValueNotifier(null);
  List<dynamic> mostrables=[];
  double padding_botones=10;
  List<dynamic> get_mostrables(){
    return usuarios.where((x)=>mostrable(x)).toList();
  }
  String busqueda="";
  bool mostrable(dynamic x){
    return x['nombre'].toString().contains(busqueda);
  }
  void finalizar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a finalizar un usuario, ya no se mostrará"),
        actions: [
          TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
          TextButton(onPressed: (){
            Navigator.of(context).pop();
            confirmar=true;
          }, child: Text("Confirmar")),
        ],
      );
    }).then((res)=>{
      if (confirmar){
        keys[get_mostrables().indexOf(x)].currentState!.mover().then((v){
          x['operativo']=false;
          api.put('usuarios',data: x);
        })
      }
    });
  }
  void cambiar_administrador(dynamic x){
    x['administrador']=!x['administrador'];
    api.put('usuarios',data: x);
  }
  void eliminar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a eliminar un usuario, ya no se mostrará. Acción irreversible"),
        actions: [
          TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
          TextButton(onPressed: (){
            Navigator.of(context).pop();
            confirmar=true;
            
          }, child: Text("Confirmar")),
        ],
      );
    }).then((res)=>{
      if (confirmar){
        keys[get_mostrables().indexOf(x)].currentState!.mover().then((v){
          api.delete('usuarios/${x['id']}');
        })
      }
    });
  }
  void seleccionar(dynamic x){
    bool f=false;
    bool e=false;
    u.value=x;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        content: column([
        ListTile(title: Text("${x['administrador']?'Deshacer':'Hacer'} administrador"),onTap:(){Navigator.of(context).pop();cambiar_administrador(x);}),
        ListTile(title: Text("Finalizar"),onTap:(){Navigator.of(context).pop();f=true;}),
        ListTile(title: Text("Eliminar"),onTap:(){Navigator.of(context).pop();e=true;})
      ]),
      );
    }).then((res){
      u.value=null;
      if (f){
        finalizar(x);
      }
      else if (e){
        eliminar(x);
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    usuarios=datos.usuarios;
    mostrables=get_mostrables();
    keys=List<GlobalKey<ItemState>>.generate(mostrables.length,(i)=>GlobalKey<ItemState>());
    return Scaffold(
      body: ValueListenableBuilder(valueListenable: u, builder: (context,sincronizado,_){
        return column(expand: true,spacing: 15,List<Item>.from(mostrables.map((x){
          bool selected=u.value==x;
          Color text_color=selected?black:light;
          return Item(key: keys[mostrables.indexOf(x)],selected: selected,(){if(minuscula(x['id'])!=minuscula(datos.usuario['id'])){seleccionar(x);}}, x['nick'],
            img:ClipRRect(borderRadius:BorderRadius.circular(2000),child:SizedBox(child:Image.network(fit: BoxFit.fill,width: 70,height: 70,'${getUrlApi()}perfiles/${x['perfil'] ?? 'default.png'}'))),
            Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
              text('${x['nombre']} ${x['apellido1']} ${x['apellido2']}',color: text_color),
              Row(spacing: 5,children: [Icon(Icons.email,size: 15,color: text_color,),text(x['email'],color:text_color)],),
              Row(spacing: 5,children: [Icon(Icons.phone,size: 15,color: text_color,),text(x['telefono'],color:text_color)],),
              Row(spacing: 5,children: [Icon(Icons.verified,size: 15,color: text_color,),text('Administrador: ${x['administrador']?'Sí':'No'}',color:text_color,)],)
            ],));}
        )));
      }),
    );
  }
}