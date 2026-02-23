import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:grp/variables.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class AddEditCentro extends StatefulWidget {
  final dynamic centro;
  final bool actualizacion;
  const AddEditCentro({super.key,this.centro,this.actualizacion=false});

  @override
  State<AddEditCentro> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<AddEditCentro> {
  late bool actualizacion=widget.actualizacion;
  late dynamic centro=widget.centro;
  ValueNotifier<dynamic> cliente=ValueNotifier(null);
  ValueNotifier<List<dynamic>> cliFiltrados=ValueNotifier([]);
  String nombre="";
  @override
  void initState() {
    super.initState();
    cliente.addListener((){
      centro['id_cliente']=cliente.value['id'];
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
  }
  void postCliente(dynamic cli,BuildContext parentContext)async{
    try{
      await api.post('Clientes',data: cli);
      cliente.value=context.read<Datos>().getCliente(cli['id']);
      Navigator.of(context).pop();
      Navigator.of(parentContext).pop();
    }
    catch(ex){
      error(context, "Cliente ya existente");
    }
  }
  void addCliente(BuildContext parentContext){
    String id_cliente=Uuid().v4();
    Map<String,dynamic> cli={
      "id":id_cliente,
      "nombre":"",
      "abierto":true
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir cliente"),
        content: column([
          Input(label: "Cliente",value: cli['nombre'],onChanged: (s){cli['nombre']=s;}),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){
          if (vacio(cli['nombre'])){
            error(context, "Faltan Campos");
          }
          else{
            postCliente(cli,parentContext);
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
            }, child: Text("Añadir $campo")),
          ]),
        );
      });
    });
  }
  void setCliente(dynamic x){
    cliente.value=x;
  }
  setValores()async{
    if (vacio(nombre)){
      error(context, 'Nombre obligatorio');
    }
    else{
      centro['nombre']=nombre;
      var accion=actualizacion?api.put:api.post;
      try{
        await accion('Centros',data:centro);
        Navigator.of(context).pop();
      }
      catch(e){
        error(context, 'Centro ya existente');
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    if (cliente.value==null){
      cliente.value=datos.getClienteByCentro(centro);
      nombre=centro['nombre'];
    }
    cliFiltrados.value=datos.clientes;
    return column(ph: 0,[column(barra: true,maxHeight: 500,spacing: 10,ph: 0,[
      selector((){openSelector(context, cliFiltrados, cliente, (x){setCliente(x);}, "Seleccionar Cliente");}, "Cliente", cliente.value['nombre']),
      Input(value: nombre,label: "Nombre",onChanged: (s){nombre=s;}),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
        TextButton(onPressed: (){setValores();}, child: Text("Confirmar")),
      ],)
    ]);
  }
}