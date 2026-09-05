import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:grp/addeditcliente.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:grp/singleitem.dart';
import 'package:grp/variables.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
class Clientes extends StatefulWidget {
  const Clientes({super.key});

  @override
  State<Clientes> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Clientes> {
  ValueNotifier<dynamic> c=ValueNotifier(null);
  List<GlobalKey<SingleItemState>> keys=[];
  List<dynamic> clientes=[];
  List<dynamic> mostrables=[];
  double padding_botones=10;
  List<dynamic> get_mostrables(){
    return clientes.where((x)=>mostrable(x)).toList();
  }
  String busqueda="";
  bool mostrable(dynamic x){
    return x['nombre'].toString().contains(busqueda);
  }
  void edit(dynamic x){
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Editar Cliente"),
        content: AddEditCliente(cliente:x,actualizacion: true,),
      );
    });
  }
  void add(){
    Map<String,dynamic> nuevo={
      "id":Uuid().v4(),
      "nombre":"",
      "abierto":true
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir Cliente"),
        content: AddEditCliente(cliente:nuevo,),
      );
    });
  }
  void finalizar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a finalizar un cliente, ya no se mostrará así como tampoco sus centros, proyectos y registros"),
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
          x['abierto']=false;
          api.put('clientes',data: x);
        })
      }
    });
  }
  void eliminar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a eliminar un cliente y con él todos sus centros, proyectos y registros. Acción irreversible"),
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
          api.delete('clientes/${x['id']}');
        })
      }
    });
  }
  void addCentro(String id_cliente,BuildContext parentContext){
    String id_centro=Uuid().v4();
    Map<String,dynamic> cen={
      "id":id_centro,
      "nombre":"",
      "id_cliente":id_cliente,
      "abierto":true,
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir centro"),
        content: column([
          Input(label: "Centro",value: cen['nombre'],onChanged: (s){cen['nombre']=s;},),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){
          if (vacio(cen['nombre'])){
            error(context, "Nombre obligatorio");
          }
          else{
            api.post('centros',data: cen).then((res){
              Fluttertoast.showToast(msg: "Centro añadido");
              Navigator.of(context).pop();
            }).catchError((onError){
              error(context, "Centro ya existente");
            });
          }
        }, child: Text("Confirmar"))],
      );
    }).then((res)=>{
      Navigator.of(parentContext).pop()
    });
  }
  void seleccionar(dynamic x){
    bool f=false;
    bool e=false;
    c.value=x;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        content: column([
        ListTile(title: Text('Añadir centro'),onTap: (){Navigator.of(context).pop();addCentro(x['id'],context);},),
        ListTile(title: Text("Editar"),onTap:(){Navigator.of(context).pop();edit(x);}),
        ListTile(title: Text("Finalizar"),onTap:(){Navigator.of(context).pop();f=true;}),
        ListTile(title: Text("Eliminar"),onTap:(){Navigator.of(context).pop();e=true;})
      ]),
      );
    }).then((res){
      c.value=null;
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
    clientes=datos.clientes;
    mostrables=get_mostrables();
    keys=List<GlobalKey<SingleItemState>>.generate(mostrables.length,(i)=>GlobalKey<SingleItemState>());
    return Scaffold(
      body: ValueListenableBuilder(valueListenable: c, builder: (context,sincronizado,_){
        return column(expand: true,spacing: 15,List<SingleItem>.from(mostrables.map((x)=>
          SingleItem(key: keys[mostrables.indexOf(x)],selected: c.value==x,(){seleccionar(x);}, x['nombre'])
        )));
      }),
      bottomNavigationBar: Container(padding: EdgeInsets.all(5),height: 60,decoration: BoxDecoration(color: dark3,border: BoxBorder.fromLTRB(top: BorderSide(color: light))),
        child: Row(mainAxisAlignment: MainAxisAlignment.end,children: [
          IconButton(onPressed: (){add();}, icon: Icon(Icons.add))
        ],),
      ),
    );
  }
}