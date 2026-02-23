import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:grp/addeditcentro.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:grp/item.dart';
import 'package:grp/radiobuttonlist.dart';
import 'package:grp/variables.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class Centros extends StatefulWidget {
  const Centros({super.key});

  @override
  State<Centros> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Centros> {
  ValueNotifier<dynamic> c=ValueNotifier(null);
  List<GlobalKey<ItemState>> keys=[];
  ValueNotifier<List<dynamic>> ids_clientes=ValueNotifier([]);
  List<dynamic> centros=[];
  List<dynamic> mostrables=[];
  double padding_botones=10;
  List<dynamic> get_mostrables(){
    return centros.where((x)=>mostrable(x)).toList();
  }
  String busqueda="";
  bool mostrable(dynamic x){
    var d=context.read<Datos>();
    return (ids_clientes.value.where((y)=>(minuscula(y['id'])==minuscula(x['id_cliente']) && y['c'])).isNotEmpty || (ids_clientes.value.where((y)=>y['c']).isEmpty)) && (d.getClienteByCentro(x)['nombre'].toString().contains(busqueda) || x['nombre'].toString().contains(busqueda));
  }
  void edit(dynamic x){
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir Centro"),
        content: AddEditCentro(centro:x,actualizacion: true,),
      );
    });
  }
  void add(){
    var d=context.read<Datos>();
    Map<String,dynamic> nuevo={
      "id":Uuid().v4(),
      "nombre":"",
      "id_cliente":d.clientes[0]['id'],
      "abierto":true
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir Centro"),
        content: AddEditCentro(centro:nuevo,),
      );
    });
  }
  void finalizar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a finalizar un centro, ya no se mostrará así como tampoco sus proyectos y registros"),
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
          api.put('Centros',data: x);
        })
      }
    });
  }
  void eliminar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a eliminar un centro y con él todos sus proyectos y registros. Acción irreversible"),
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
          api.delete('Centros/${x['id']}');
        })
      }
    });
  }
  void addProyecto(String id_centro,BuildContext parentContext){
    String id_proyecto=Uuid().v4();
    DateTime actual=DateTime.now();
    Map<String,dynamic> pro={
      "id":id_proyecto,
      "nombre":"",
      "id_centro":id_centro,
      "descripcion":"",
      "inicio":getFechaTexto('${actual.day}/${actual.month}/${actual.year} ${actual.hour}:${actual.minute}'),
      "fin":null,
      "abierto":true,
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir proyecto"),
        content: column([
          Input(label: "Proyecto",value: pro['nombre'],onChanged: (s){pro['nombre']=s;},),
          Input(label: "Descripción del Proyecto",value: pro['descripcion'],onChanged: (s){pro['descripcion']=s;},),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){
          if (vacio(pro['nombre']) || vacio(pro['descripcion'])){
            error(context, "Faltan Campos");
          }
          else{
            api.post('Proyectos',data: pro).then((res){
              Fluttertoast.showToast(msg: "Proyecto añadido");
              Navigator.of(context).pop();
            }).catchError((onError){
              error(context, "Proyecto ya existente");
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
        ListTile(title: Text('Añadir proyecto'),onTap: (){Navigator.of(context).pop();addProyecto(x['id'],context);},),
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
  void limpiar(){
    var d=context.read<Datos>();
    ids_clientes.value=List.from(d.getClientesConCentro().map((x)=>{'id':x['id'],'c':false,'s':true}));
    d.setFiltrado("");
  }
  void showClientes(){
    showDialog(context: context, builder: (BuildContext context){
      var d=context.watch<Datos>();
      return AlertDialog(
        title: Text("Clientes"),
        content: RadiobuttonList(contexto: context,lista: d.getClientesConCentro(),ids: ids_clientes,actualizar: (ids,index){actualizar_clientes(ids,index);},)
      );
    });
  }
  void actualizar_clientes(List<dynamic> ids,int index){
    var d=context.read<Datos>();
    ids_clientes.value=List.from(ids);
    d.setFiltrado("${d.getClientesConCentro()[index]['nombre']}");
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    centros=datos.centros;
    if (ids_clientes.value.isEmpty){
      ids_clientes.value=List<dynamic>.from(datos.getClientesConCentro().map((x)=>{'id':x['id'],'c':false,'s':true}));
    }
    if (ids_clientes.value.length>datos.getClientesConCentro().length){
      dynamic cliente=ids_clientes.value.where((x)=>datos.getClienteConCentro(x['id'])==null).toList()[0];
      if (ids_clientes.value.where((x)=>x['c']).isNotEmpty){
        dynamic checkeado=ids_clientes.value.where((x)=>x['c']).toList()[0];
        if (checkeado==cliente){
          datos.setFiltrado('',nl: false);
        }
      }
      ids_clientes.value.remove(cliente);
    }
    if (ids_clientes.value.length<datos.getClientesConCentro().length){
      dynamic checkeado;
      if (ids_clientes.value.where((x)=>x['c']).isNotEmpty){
        checkeado=ids_clientes.value.where((x)=>x['c']).toList()[0];
      }
      ids_clientes.value=List<dynamic>.from(datos.getClientesConCentro().map((x)=>{'id':x['id'],'c':checkeado!=null && minuscula(checkeado['id'])==minuscula(x['id']),'s':true}));
    }
    if (ids_clientes.value.where((x)=>x['c']).isNotEmpty){
      dynamic cliente=ids_clientes.value.where((x)=>x['c']).toList()[0];
      datos.setFiltrado('${datos.getCliente(cliente['id'])['nombre']}',nl:false);
    }
    mostrables=get_mostrables();
    keys=List<GlobalKey<ItemState>>.generate(mostrables.length,(i)=>GlobalKey<ItemState>());
    return Scaffold(
      appBar: AppBar(
        title: Text("Filtro",style: TextStyle(fontSize: 20),),
        backgroundColor: dark,
        foregroundColor: gold,
        surfaceTintColor: dark,
        actions: [
          TextButton(onPressed: (){limpiar();}, style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(dark),foregroundColor:  WidgetStatePropertyAll(gold)),child: Text("LIMPIAR"),),
          TextButton(onPressed: (){showClientes();}, style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(dark),foregroundColor:  WidgetStatePropertyAll(gold)), child: Text("CLIENTES"),),
        ],
      ),
      body: ValueListenableBuilder(valueListenable: c, builder: (context,sincronizado,_){
        return column(expand: true,border_top: true,spacing: 15,List<Item>.from(mostrables.map((x)=>
          Item(key: keys[mostrables.indexOf(x)],selected: c.value==x,(){seleccionar(x);}, x['nombre'], 
            Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
            text('${datos.getClienteByCentro(x)['nombre']}',color: c.value==x?black:light),
          ],))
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