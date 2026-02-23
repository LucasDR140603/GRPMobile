import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'variables.dart';
class AddEditRegistro extends StatefulWidget {
  final dynamic registro;
  final bool actualizacion;
  const AddEditRegistro({super.key,this.registro,this.actualizacion=false});

  @override
  State<AddEditRegistro> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<AddEditRegistro> {
  late bool actualizacion=widget.actualizacion;
  late dynamic registro=widget.registro;
  ValueNotifier<dynamic> cliente=ValueNotifier(null);
  ValueNotifier<dynamic> centro=ValueNotifier(null);
  ValueNotifier<dynamic> proyecto=ValueNotifier(null);
  ValueNotifier<List<dynamic>> cliFiltrados=ValueNotifier([]);
  ValueNotifier<List<dynamic>> cenFiltrados=ValueNotifier([]);
  ValueNotifier<List<dynamic>> proFiltrados=ValueNotifier([]);
  String descripcion="";
  String observaciones="";
  bool terminado=false;
  dynamic gasto;
  TextEditingController controlador_observaciones=TextEditingController();
  TextEditingController c_km=TextEditingController();
  TextEditingController c_desplazamiento=TextEditingController();
  TextEditingController c_manutencion=TextEditingController();
  TextEditingController c_alojamiento=TextEditingController();
  List<dynamic> clientes_con_proyectos(){
    var d=context.read<Datos>();
    return d.clientes.where((x)=>d.centros.where((y)=>minuscula(y['id_cliente'])==minuscula(x['id']) && d.proyectos.where((z)=>minuscula(z['id_centro'])==minuscula(y['id'])).isNotEmpty).isNotEmpty).toList();
  }
  List<dynamic> centros_con_proyectos(){
    var d=context.read<Datos>();
    return d.centros.where((x)=>d.proyectos.where((z)=>minuscula(z['id_centro'])==minuscula(x['id'])).isNotEmpty && minuscula(x['id_cliente'])==minuscula(cliente.value['id'])).toList();
  }
  List<dynamic> proyectos(){
    var d=context.read<Datos>();
    return d.proyectos.where((x)=>minuscula(x['id_centro'])==minuscula(centro.value['id'])).toList();
  }
  @override
  void initState() {
    super.initState();
    var d=context.read<Datos>();
    descripcion=registro['descripcion']??"";
    observaciones=registro['observaciones']??"";
    terminado=registro['fin']!=null;
    controlador_observaciones=TextEditingController(text: observaciones);
    cliente.value=d.clientes.where((x)=>x['id']==registro['id_cliente']).toList()[0];
    centro.value=d.centros.where((x)=>x['id']==registro['id_centro']).toList()[0];
    proyecto.value=d.proyectos.where((x)=>x['id']==registro['id_proyecto']).toList()[0];
    cliFiltrados.value=clientes_con_proyectos();
    cenFiltrados.value=centros_con_proyectos();
    proFiltrados.value=proyectos();
    cliente.addListener((){
      registro['cliente']=cliente.value['nombre'];
      registro['id_cliente']=cliente.value['id'];
      if (centro.value['id_cliente']!=cliente.value['id']){
        cenFiltrados.value=centros_con_proyectos();
        centro.value=cenFiltrados.value[0];
      }
    });
    centro.addListener((){
      registro['centro']=centro.value['nombre'];
      registro['id_centro']=centro.value['id'];
      if (proyecto.value['id_centro']!=centro.value['id']){
        proFiltrados.value=proyectos();
        proyecto.value=proFiltrados.value[0];
      }
    });
    proyecto.addListener((){
      registro['proyecto']=proyecto.value['nombre'];
      registro['id_proyecto']=proyecto.value['id'];
      setState((){

      });
    });
    cliFiltrados.addListener((){
      if (!cliFiltrados.value.contains(cliente.value)){
        if (cliFiltrados.value.where((x)=>x['id']==cliente.value['id']).isNotEmpty){
          cliente.value=cliFiltrados.value.where((x)=>x['id']==cliente.value['id']).toList()[0];
        }
        else{
          cliente.value=cliFiltrados.value[0];
        }
      }
    });
    cenFiltrados.addListener((){
      if (!cenFiltrados.value.contains(centro.value)){
        if (cenFiltrados.value.where((x)=>x['id']==centro.value['id']).isNotEmpty){
          centro.value=cenFiltrados.value.where((x)=>x['id']==centro.value['id']).toList()[0];
        }
        else{
          centro.value=cenFiltrados.value[0];
        }
      }
    });
    proFiltrados.addListener((){
      if (!proFiltrados.value.contains(proyecto.value)){
        if (proFiltrados.value.where((x)=>x['id']==proyecto.value['id']).isNotEmpty){
          proyecto.value=proFiltrados.value.where((x)=>x['id']==proyecto.value['id']).toList()[0];
        }
        else{
          proyecto.value=proFiltrados.value[0];
        }
      }
    });
  }
  void showF(DateTime initialdate,DateTime firstdate,DateTime lastdate, Function(DateTime) onDateChanged){
    DateTime fecha=initialdate;
    showDialog(barrierDismissible: false,context: context,builder: (BuildContext context){
      return AlertDialog(
        title: Text("Día de Inicio"),
        content:SizedBox(width: 300,height:300,child:CalendarDatePicker(
          initialDate: initialdate,
          firstDate: firstdate,
          lastDate: lastdate,
          onDateChanged: (value){
            fecha=DateTime(value.year,value.month,value.day,initialdate.hour,initialdate.minute);
          },
          )
        ),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();},child: Text("Cancelar"),),TextButton(onPressed: (){Navigator.of(context).pop();onDateChanged(fecha);},child: Text("Confirmar"),)],
      );
    });
  }
  void showH(DateTime initialdate,DateTime firstdate,DateTime lastdate, Function(DateTime) onDateChanged,bool limit)async{
    TimeOfDay initial=TimeOfDay(hour: initialdate.hour,minute: initialdate.minute);
    TimeOfDay? picked=await showTimePicker(context: context, initialTime: initial);
    if (picked!=null){
      DateTime fecha=DateTime(initialdate.year,initialdate.month,initialdate.day,picked.hour,picked.minute);
      if (fecha.compareTo(firstdate)<0){
        fecha=firstdate;
      }
      if (fecha.compareTo(lastdate)>0 && limit){
        fecha=lastdate;
      }
      onDateChanged(fecha);
    }
  }
  void setInicio(DateTime f){
    setState((){
      registro['inicio']=getTextoFecha2(f);
    });
  }
  void setFin(DateTime f){
    setState((){
      registro['fin']=getTextoFecha2(f);
    });
  }
  void setCliente(dynamic x){
    cliente.value=x;
  }
  void setCentro(dynamic x){
    centro.value=x;
  }
  void setProyecto(dynamic x){
    proyecto.value=x;
  }
  void postCliente(dynamic cli,dynamic cen,dynamic pro,BuildContext parentContext)async{
    try{
      await api.post('Clientes',data: cli);
      try{
        await api.post('Centros',data: cen);
        try{
          await api.post('Proyectos',data: pro);
          cliente.value=context.read<Datos>().clientes.where((x)=>x['id'].toString().toLowerCase()==cli['id'].toString().toLowerCase()).toList()[0];
          Navigator.of(context).pop();
          Navigator.of(parentContext).pop();
        }
        catch(ex){
          api.delete('Clientes/${cli['id']}');
          error(context, "Proyecto ya existente");
        }
      }
      catch(ex){
        api.delete('Clientes/${cli['id']}');
        error(context, "Centro ya existente");
      }
    }
    catch(ex){
      error(context, "Cliente ya existente");
    }
  }
  void postCentro(dynamic cen,dynamic pro,BuildContext parentContext)async{
    try{
      await api.post('Centros',data: cen);
      try{
        await api.post('Proyectos',data: pro);
        setState((){
          centro.value=context.read<Datos>().centros.where((x)=>x['id'].toString().toLowerCase()==cen['id'].toString().toLowerCase()).toList()[0];
        });
        Navigator.of(context).pop();
        Navigator.of(parentContext).pop();
      }
      catch(ex){
        api.delete('Centros/${cen['id']}');
        error(context, "Proyecto ya existente");
      }
    }
    catch(ex){
      error(context, "Centro ya existente");
    }
  }
  void postProyecto(dynamic pro,BuildContext parentContext)async{
    try{
      await api.post('Proyectos',data: pro).then((res)=>{
        setState((){
          proyecto.value=context.read<Datos>().proyectos.where((x)=>x['id'].toString().toLowerCase()==pro['id'].toString().toLowerCase()).toList()[0];
        }),
        Navigator.of(context).pop(),
        Navigator.of(parentContext).pop(),
      });
    }
    catch(ex){
      error(context, "Proyecto ya existente");
    }
  }
  void addCliente(BuildContext parentContext){
    String id_cliente=Uuid().v4();
    String id_centro=Uuid().v4();
    String id_proyecto=Uuid().v4();
    DateTime actual=DateTime.now();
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
        title: Text("Añadir cliente"),
        content: column([
          Input(label: "Cliente",value: cli['nombre'],onChanged: (s){cli['nombre']=s;}),
          Input(label: "Centro",value: cen['nombre'],onChanged: (s){cen['nombre']=s;},),
          Input(label: "Proyecto",value: pro['nombre'],onChanged: (s){pro['nombre']=s;},),
          Input(label: "Descripción del Proyecto",value: pro['descripcion'],onChanged: (s){pro['descripcion']=s;},),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){
          if (vacio(cli['nombre']) || vacio(cen['nombre']) || vacio(pro['nombre']) || vacio(pro['descripcion'])){
            error(context, "Faltan Campos");
          }
          else{
            postCliente(cli,cen,pro,parentContext);
          }
        }, child: Text("Confirmar"))],
      );
    });
  }
  void addCentro(String id_cliente,BuildContext parentContext){
    String id_centro=Uuid().v4();
    String id_proyecto=Uuid().v4();
    DateTime actual=DateTime.now();
    Map<String,dynamic> cen={
      "id":id_centro,
      "nombre":"",
      "id_cliente":id_cliente,
      "abierto":true
    };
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
        title: Text("Añadir centro"),
        content: column([
          Input(label: "Centro",value: cen['nombre'],onChanged: (s){cen['nombre']=s;},),
          Input(label: "Proyecto",value: pro['nombre'],onChanged: (s){pro['nombre']=s;},),
          Input(label: "Descripción del Proyecto",value: pro['descripcion'],onChanged: (s){pro['descripcion']=s;},),
        ]),
        actions: [TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),TextButton(onPressed: (){
          if (vacio(cen['nombre']) || vacio(pro['nombre']) || vacio(pro['descripcion'])){
            error(context, "Faltan Campos");
          }
          else{
            postCentro(cen,pro,parentContext);
          }
        }, child: Text("Confirmar"))],
      );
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
            postProyecto(pro,parentContext);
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
                else if (campo=='Proyecto'){
                  addProyecto(centro.value['id'],context);
                }
              }, child: Text("Añadir $campo")),
            ]),
          );
        });
      });
    }
  showObservaciones(){
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Historial de Observaciones"),
        content: ValueListenableBuilder(valueListenable: context.watch<Datos>().lista_observaciones, builder: (context,sincronizada,_){
          return column(barra: true,maxHeight: 200,List<Widget>.from(sincronizada.map((x)=>
            ListTile(onTap: (){Navigator.of(context).pop();setState((){observaciones=x;controlador_observaciones.text=x;});},title: Text(x),)
          )));
        })
      );
    });
  }
  setGastos(dynamic x){
    gasto['km']=x['km'];
    gasto['desplazamiento']=x['desplazamiento'];
    gasto['manutencion']=x['manutencion'];
    gasto['alojamiento']=x['alojamiento'];
    c_km.text=gasto['km'].toString();
    c_desplazamiento.text=gasto['desplazamiento'].toString();
    c_manutencion.text=gasto['manutencion'].toString();
    c_alojamiento.text=gasto['alojamiento'].toString();
  }
  showGastos(){
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Historial de Gastos"),
        content: scroller(DataTable(
          columnSpacing: 5,
          horizontalMargin: 0,
          showCheckboxColumn: false,
          columns: [DataColumn(label: Text("Km")),DataColumn(label:Text("Desplazamiento")),DataColumn(label:Text("Manutención")),DataColumn(label:Text("Alojamiento"))],
          rows: List<DataRow>.from(context.watch<Datos>().lista_gastos.value.map((e)=>(DataRow(onSelectChanged: (b){Navigator.of(context).pop();setGastos(e);},cells: [
            DataCell(Text(e['km'].toString())),
            DataCell(Text(e['desplazamiento'].toString())),
            DataCell(Text(e['manutencion'].toString())),
            DataCell(Text(e['alojamiento'].toString())),
          ]))))
        )),
      );
    });
  }
  setValores(){
    registro['descripcion']=vacio(descripcion)?null:descripcion;
    registro['observaciones']=vacio(observaciones)?null:observaciones;
    var accion=actualizacion?api.put:api.post;
    accion('Registros',data:getRegistroApi(registro)).then((res)=>{
      api.post('Gastos',data:gasto)
    });
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    if ((actualizacion && datos.registros.where((x)=>minuscula(x['id'])==minuscula(registro['id'])).isEmpty) || datos.usuario==null){
      Navigator.of(context).pop();
    }
    if (gasto==null){
      gasto=datos.gastos.where((x)=>x['id_registro']==registro['id']).toList().isEmpty?<String,dynamic>{
        "id_registro":registro['id'],
        "km":0.0,
        "desplazamiento":0.0,
        "manutencion":0.0,
        "alojamiento":0.0
      }:datos.gastos.where((x)=>x['id_registro']==registro['id']).toList()[0];
      c_km=TextEditingController(text: "${gasto['km']}");
      c_desplazamiento=TextEditingController(text: "${gasto['desplazamiento']}");
      c_manutencion=TextEditingController(text: "${gasto['manutencion']}");
      c_alojamiento=TextEditingController(text: "${gasto['alojamiento']}");
    }
    List<dynamic> clientes_con_proyectos(){
      return datos.clientes.where((x)=>datos.centros.where((y)=>minuscula(y['id_cliente'])==minuscula(x['id']) && datos.proyectos.where((z)=>minuscula(z['id_centro'])==minuscula(y['id'])).isNotEmpty).isNotEmpty).toList();
    }
    List<dynamic> centros_con_proyectos(){
      return datos.centros.where((x)=>datos.proyectos.where((z)=>minuscula(z['id_centro'])==minuscula(x['id'])).isNotEmpty && minuscula(x['id_cliente'])==minuscula(cliente.value['id'])).toList();
    }
    List<dynamic> proyectos(){
      return datos.proyectos.where((x)=>minuscula(x['id_centro'])==minuscula(centro.value['id'])).toList();
    }
    cliFiltrados.value=clientes_con_proyectos();
    cenFiltrados.value=centros_con_proyectos();
    proFiltrados.value=proyectos();
    return column(ph: 0,[column(barra: true,maxHeight: 500,spacing: 10,ph: 0,[
      selector((){openSelector(context, cliFiltrados, cliente, (x){setCliente(x);}, "Seleccionar Cliente");}, "Cliente", cliente.value['nombre']),
      selector((){openSelector(context, cenFiltrados, centro, (x){setCentro(x);}, "Seleccionar Centro");}, "Centro", centro.value['nombre']),
      selector((){openSelector(context, proFiltrados, proyecto, (x){setProyecto(x);}, "Seleccionar Proyecto");}, "Proyecto", proyecto.value['nombre']),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        Text("Inicio"),
        Row(spacing: 10,children: [
          TextButton(onPressed: (){showF(getFecha(registro['inicio']), DateTime(2000),registro['fin']!=null?getFecha(registro['fin']):DateTime.now(), setInicio);}, child: Text(getFechaTextoDia(registro['inicio']))),
          TextButton(onPressed: (){showH(getFecha(registro['inicio']), DateTime(2000),registro['fin']!=null?getFecha(registro['fin']):DateTime.now(), setInicio,registro['fin']!=null);}, child: Text(getFechaTextoHora(registro['inicio']))),
        ],),
      ],),
      if(!terminado)
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children:[Text('Terminado'),Switch(value: registro['fin']!=null, onChanged: (b){
        DateTime inicio=getFecha(registro['inicio']);
        DateTime actual=inicio.compareTo(DateTime.now())>0?inicio:DateTime.now();
        setState((){registro['fin']=b?"${inicio.day.toString().padLeft(2,"0")}/${inicio.month.toString().padLeft(2,"0")}/${inicio.year} ${actual.hour.toString().padLeft(2,"0")}:${actual.minute.toString().padLeft(2,"0")}":null;});}),]),
      if(registro['fin']!=null)
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        Text("Fin"),
        Row(spacing: 10,children: [
          TextButton(onPressed: (){showF(getFecha(registro['fin']), getFecha(registro['inicio']),DateTime.now(), setFin);}, child: Text(getFechaTextoDia(registro['fin']))),
          TextButton(onPressed: (){showH(getFecha(registro['fin']), getFecha(registro['inicio']),DateTime.now(), setFin,false);}, child: Text(getFechaTextoHora(registro['fin']))),
        ],),
      ],),
      Input(value: descripcion,label: "Descripción",onChanged: (s){descripcion=s;},tipo: TextInputType.multiline,),
      Input(controller: controlador_observaciones,value: observaciones,label: "Observaciones",onChanged: (s){observaciones=s;},tipo: TextInputType.multiline,),
      ElevatedButton(onPressed: (){showObservaciones();}, child: Text("Historial de Observaciones")),
      Input(controller: c_km,value: gasto['km'].toString(),label: "Km",onChanged: (s){gasto['km']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
      Input(controller: c_desplazamiento,value: gasto['desplazamiento'].toString(),label: "Desplazamiento",onChanged: (s){gasto['desplazamiento']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
      Input(controller: c_manutencion,value: gasto['manutencion'].toString(),label: "Manutencion",onChanged: (s){gasto['manutencion']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
      Input(controller: c_alojamiento,value: gasto['alojamiento'].toString(),label: "Alojamiento",onChanged: (s){gasto['alojamiento']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
      ElevatedButton(onPressed: (){showGastos();}, child: Text("Historial de Gastos")),
    ]),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
        TextButton(onPressed: (){Navigator.of(context).pop();setValores();}, child: Text("Confirmar")),
      ],)
    ]);
  }
}