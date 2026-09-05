import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:grp/variables.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class AddEditProyecto extends StatefulWidget {
  final dynamic proyecto;
  final bool actualizacion;
  const AddEditProyecto({super.key,this.proyecto,this.actualizacion=false});

  @override
  State<AddEditProyecto> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<AddEditProyecto> {
  late bool actualizacion=widget.actualizacion;
  late dynamic proyecto=widget.proyecto;
  ValueNotifier<dynamic> cliente=ValueNotifier(null);
  ValueNotifier<dynamic> centro=ValueNotifier(null);
  ValueNotifier<List<dynamic>> cliFiltrados=ValueNotifier([]);
  ValueNotifier<List<dynamic>> cenFiltrados=ValueNotifier([]);
  String nombre="";
  String descripcion="";
  @override
  void initState() {
    super.initState();
    cliente.addListener((){
      if (minuscula(centro.value['id_cliente'])!=minuscula(cliente.value['id'])){
        cenFiltrados.value=context.read<Datos>().centros.where((x)=>minuscula(x['id_cliente'])==minuscula(cliente.value['id'])).toList();
      }
    });
    centro.addListener((){
      proyecto['id_centro']=centro.value['id'];
      setState((){

      });
    });
    cliFiltrados.addListener((){
      if (!cliFiltrados.value.contains(cliente.value)){
        if (cliFiltrados.value.where((x)=>minuscula(x['id'])==minuscula(cliente.value['id'])).isNotEmpty){
          cliente.value=cliFiltrados.value.where((x)=>minuscula(x['id'])==minuscula(cliente.value['id'])).toList()[0];
        }
        else{
          cliente.value=cliFiltrados.value[0];
        }
      }
    });
    cenFiltrados.addListener((){
      if (!cenFiltrados.value.contains(centro.value)){
        if (cenFiltrados.value.where((x)=>minuscula(x['id'])==minuscula(centro.value['id'])).isNotEmpty){
          centro.value=cenFiltrados.value.where((x)=>minuscula(x['id'])==minuscula(centro.value['id'])).toList()[0];
        }
        else{
          centro.value=cenFiltrados.value[0];
        }
      }
    });
  }
  void postCliente(dynamic cli,dynamic cen,BuildContext parentContext)async{
    try{
      await api.post('clientes',data: cli);
      try{
        await api.post('centros',data: cen);
        cliente.value=context.read<Datos>().getCliente(cli['id']);
        Navigator.of(context).pop();
        Navigator.of(parentContext).pop();
      }
      catch(ex){
        api.delete('clientes/${cli['id']}');
        error(context, "Centro ya existente");
      }
    }
    catch(ex){
      error(context, "Cliente ya existente");
    }
  }
  void postCentro(dynamic cen,BuildContext parentContext)async{
    try{
      await api.post('centros',data: cen);
      centro.value=context.read<Datos>().getCentro(cen['id']);
      Navigator.of(context).pop();
      Navigator.of(parentContext).pop();
    }
    catch(ex){
      error(context, "Centro ya existente");
    }
  }
  void addCliente(BuildContext parentContext){
    String id_cliente=Uuid().v4();
    String id_centro=Uuid().v4();
    Map<String,dynamic> cli={
      "id":id_cliente,
      "nombre":"",
      "abierto":true
    };
    Map<String,dynamic> cen={
      "id":id_centro,
      "nombre":"",
      "id_cliente":id_cliente,
      "abierto":true
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir cliente"),
        content: column([
          Input(label: "Cliente",value: cli['nombre'],onChanged: (s){cli['nombre']=s;}),
          Input(label: "Centro",value: cen['nombre'],onChanged: (s){cen['nombre']=s;},),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){
          if (vacio(cli['nombre']) || vacio(cen['nombre'])){
            error(context, "Faltan Campos");
          }
          else{
            postCliente(cli,cen,parentContext);
          }
        }, child: Text("Confirmar"))],
      );
    });
  }
  void addCentro(String id_cliente,BuildContext parentContext){
    String id_centro=Uuid().v4();
    Map<String,dynamic> cen={
      "id":id_centro,
      "nombre":"",
      "id_cliente":id_cliente,
      "abierto":true
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir centro"),
        content: column([
          Input(label: "Centro",value: cen['nombre'],onChanged: (s){cen['nombre']=s;},),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){
          if (vacio(cen['nombre'])){
            error(context, "Faltan Campos");
          }
          else{
            postCentro(cen,parentContext);
          }
        }, child: Text("Confirmar"))],
      );
    });
  }
  openSelector(BuildContext context,ValueNotifier<List<dynamic>> lista, ValueNotifier<dynamic> actual,Function(dynamic o) f,String title){
      String busqueda="";
      String campo=title.split(" ")[1];
      showDialog(context: context, builder: (BuildContext context){
        return StatefulBuilder(builder: (context,setState){
          var datos=context.watch<Datos>();
          return AlertDialog(
            title: Text(title),
            content: Column(mainAxisSize: MainAxisSize.min,children:[
              Input(value: busqueda,label: "Buscar",onChanged: (s){setState((){busqueda=s;});},),
              ValueListenableBuilder<List<dynamic>>(
                valueListenable: lista,
                builder: (context,sincronizada,_){
                  return column(maxHeight: 200,barra: true,List<Widget>.from(lista.value.where((x)=>x['nombre'].toString().contains(busqueda)).map((x)=>
                    RadioMenuButton(value: x,groupValue: actual.value,onChanged: (val){f(val);Navigator.of(context).pop();},child: Text(x['nombre'])),
                  )));
                }),
              if (datos.usuario['administrador'])
              ElevatedButton(onPressed: (){
                if (campo=='Cliente'){
                  addCliente(context);
                }
                else if (campo=='Centro'){
                  addCentro(cliente.value['id'],context);
                }
              }, child: Text("Añadir $campo")),
            ]),
          );
        });
      });
    }
  void setCliente(dynamic x){
    cliente.value=x;
  }
  void setCentro(dynamic x){
    centro.value=x;
  }
  setValores()async{
    if (vacio(nombre)){
      error(context, 'Nombre y obligatorio');
    }
    else{
      proyecto['inicio']=proyecto['inicio'].replaceAll('T',' ');
      proyecto['nombre']=nombre;
      proyecto['descripcion']=vacio(descripcion)?null:descripcion;
      var accion=actualizacion?api.put:api.post;
      try{
        await accion('proyectos',data:proyecto);
        Navigator.of(context).pop();
      }
      catch(e){
        error(context, 'Proyecto ya existente');
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    if (cliente.value==null){
      centro.value=datos.getCentroByProyecto(proyecto);
      cliente.value=datos.getClienteByProyecto(proyecto);
      nombre=proyecto['nombre'];
      descripcion=proyecto['descripcion'] ?? "";
    }
    cliFiltrados.value=datos.getClientesConCentro();
    cenFiltrados.value=datos.centros.where((x)=>minuscula(x['id_cliente'])==minuscula(cliente.value['id'])).toList();
    return column(ph: 0,[column(barra: true,maxHeight: 500,spacing: 10,ph: 0,[
      selector((){openSelector(context, cliFiltrados, cliente, (x){setCliente(x);}, "Seleccionar Cliente");}, "Cliente", cliente.value['nombre']),
      selector((){openSelector(context, cenFiltrados, centro, (x){setCentro(x);}, "Seleccionar Centro");}, "Centro", centro.value['nombre']),
      Input(value: nombre,label: "Nombre",onChanged: (s){nombre=s;}),
      Input(value: descripcion,label: "Descripción",onChanged: (s){descripcion=s;},tipo: TextInputType.multiline,),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
          TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
          TextButton(onPressed: (){setValores();}, child: Text("Confirmar")),
      ],)
    ]);
  }
}