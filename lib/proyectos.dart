import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:grp/addeditproyecto.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:grp/item.dart';
import 'package:grp/radiobuttonlist.dart';
import 'package:grp/variables.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class Proyectos extends StatefulWidget {
  const Proyectos({super.key});

  @override
  State<Proyectos> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Proyectos> {
  ValueNotifier<dynamic> p=ValueNotifier(null);
  List<GlobalKey<ItemState>> keys=[];
  DateTime inicio=DateTime(2000);
  DateTime fin=DateTime.now();
  ValueNotifier<List<dynamic>> ids_clientes=ValueNotifier([]);
  ValueNotifier<List<dynamic>> ids_centros=ValueNotifier([]);
  List<dynamic> proyectos=[];
  List<dynamic> mostrables=[];
  double padding_botones=10;
  @override
  void initState(){
    super.initState();
    
  }
  List<dynamic> get_mostrables(){
    return proyectos.where((x)=>mostrable(x)).toList();
  }
  bool dentro_intervalo(dynamic x){
    DateTime inicio_proyecto=DateTime.parse(x['inicio']);
    return inicio.compareTo(DateTime.parse(x['inicio']))<=0 && DateTime(fin.year,fin.month,fin.day).compareTo(DateTime(inicio_proyecto.year,inicio_proyecto.month,inicio_proyecto.day))>=0;
  }
  String busqueda="";
  bool mostrable(dynamic x){
    var d=context.read<Datos>();
    return (ids_centros.value.where((y)=>(minuscula(y['id'])==minuscula(x['id_centro']) && y['c'])).isNotEmpty || (ids_centros.value.where((y)=>y['c']).isEmpty && (ids_centros.value.where((y)=>y['s'] && minuscula(y['id'])==minuscula(x['id_centro'])).isNotEmpty))) && dentro_intervalo(x) && (d.getClienteByProyecto(x)['nombre'].toString().contains(busqueda) || d.getCentroByProyecto(x)['nombre'].toString().contains(busqueda) || x['nombre'].toString().contains(busqueda) || x['descripcion'].toString().contains(busqueda));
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
  void showDescripcion(dynamic x){
    String descripcion=x['descripcion']??"";
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Descripción"),
        content: column([Input(value: descripcion,label: "Descripción",onChanged: (s){descripcion=s;},tipo: TextInputType.multiline,)]),
        actions: [
          TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
          TextButton(onPressed: (){Navigator.of(context).pop();x['descripcion']=vacio(descripcion)?null:descripcion;api.put('Proyectos',data:x);}, child: Text("Confirmar")),
        ],
      );
    });
  }
  void iniciar(dynamic x){
    var d=context.read<Datos>();
    Map<String,dynamic> nuevo={
      "id":Uuid().v4(),
      "id_proyecto":x['id'],
      "inicio":getFechaTexto(getTextoFecha2(DateTime.now())),
      "fin":null,
      "descripcion":null,
      "observaciones":null,
      "id_usuario":d.usuario['id']
    };
    api.post('registros',data: nuevo);
    Fluttertoast.showToast(msg: "Registro añadido");
  }
  void terminar(dynamic x){
    var d=context.read<Datos>();
    dynamic r=Map<String,dynamic>.from(d.getRegistroSinTerminar(x));
    r['inicio']=getFechaTexto(r['inicio']);
    r['fin']=getFechaTexto(getTextoFecha2(DateTime.now()));
    api.put('registros',data: r);
  }
  void edit(dynamic x){
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Editar ${x['nombre']}"),
        content: AddEditProyecto(proyecto:x,actualizacion: true,),
      );
    });
  }
  void add(){
    var d=context.read<Datos>();
    Map<String,dynamic> nuevo={
      "nombre":"",
      "id_centro":d.centros[0]['id'],
      "descripcion":null,
      "inicio":getFechaTexto(getTextoFecha2(DateTime.now())),
      "fin":null
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir Proyecto"),
        content: AddEditProyecto(proyecto:nuevo,),
      );
    });
  }
  void finalizar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a finalizar un proyecto, ya no se mostrará así como tampoco sus registros"),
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
          x['fin']=getFechaTexto(getTextoFecha2(DateTime.now()));
          x['abierto']=false;
          api.put('proyectos',data: x);
        })
      }
    });
  }
  void eliminar(dynamic x){
    bool confirmar=false;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Alerta"),
        content: Text("Va a eliminar un proyecto y con él todos sus registros. Acción irreversible"),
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
          api.delete('proyectos/${x['id']}');
        })
      }
    });
  }
  void seleccionar(dynamic x){
    bool f=false;
    bool e=false;
    p.value=x;
    var d=context.read<Datos>();
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        content: column([
        ListTile(title: Text(d.proyecto_terminado(x)?"Iniciar":"Terminar"),onTap: (){Navigator.of(context).pop();d.proyecto_terminado(x)?iniciar(x):terminar(x);},),
        if(context.watch<Datos>().usuario['administrador'])
        ...[
        ListTile(title: Text("Editar"),onTap:(){Navigator.of(context).pop();edit(x);}),
        ListTile(title: Text("Finalizar"),onTap:(){Navigator.of(context).pop();f=true;}),
        ListTile(title: Text("Eliminar"),onTap:(){Navigator.of(context).pop();e=true;})]
      ]),
      );
    }).then((res){
      p.value=null;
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
    ids_clientes.value=List.from(d.getClientesConProyecto().map((x)=>{'id':x['id'],'c':false,'s':true}));
    d.setFiltrado("");
  }
  void showClientes(){
    showDialog(context: context, builder: (BuildContext context){
      var d=context.watch<Datos>();
      return AlertDialog(
        title: Text("Clientes"),
        content: RadiobuttonList(contexto: context,lista: d.getClientesConProyecto(),ids: ids_clientes,actualizar: (ids,index){actualizar_clientes(ids,index);},)
      );
    });
  }
  void showCentros(){
    showDialog(context: context, builder: (BuildContext context){
      var d=context.watch<Datos>();
      return AlertDialog(
        title: Text("Centros"),
        content: RadiobuttonList(contexto: context,lista: d.getCentrosConProyecto(),ids: ids_centros,actualizar: (ids,index){actualizar_centros(ids,index);},)
      );
    });
  }
  void actualizar_clientes(List<dynamic> ids,int index){
    var d=context.read<Datos>();
    ids_clientes.value=List.from(ids);
    //ids_centros.value=List.from(d.centros.map((x)=>ids_clientes.value.contains(x['id_cliente']) && d.proyectos.where((y)=>minuscula(y['id_centro'])==minuscula(x['id'])).toList().isNotEmpty?x['id']:"no"));
    d.setFiltrado("${d.getClientesConProyecto()[index]['nombre']}${ids_centros.value.where((x)=>x['c']).isNotEmpty?' > ${d.getCentrosConProyecto().where((x)=>minuscula(x['id'])==minuscula(ids_centros.value.where((y)=>y['c']).toList()[0]['id'])).toList()[0]['nombre']}':''}");
  }
  void actualizar_centros(List<dynamic> ids,int index){
    var d=context.read<Datos>();
    ids_centros.value=ids;
    d.setFiltrado("${d.getClienteByCentro(d.getCentrosConProyecto()[index])['nombre']} > ${d.getCentrosConProyecto()[index]['nombre']}");
  }
  @override
  Widget build(BuildContext context) {
    var datos=context.watch<Datos>();
    proyectos=datos.proyectos;
    if (ids_clientes.value.isEmpty){
      ids_clientes.value=List<dynamic>.from(datos.getClientesConProyecto().map((x)=>{'id':x['id'],'c':false,'s':true}));
      ids_centros.value=List<dynamic>.from(datos.getCentrosConProyecto().map((x)=>{'id':x['id'],'c':false,'s':true}));
      ids_clientes.addListener((){
        if (ids_clientes.value.where((x)=>x['c']).isNotEmpty){
          dynamic cliente=ids_clientes.value.where((x)=>x['c']).toList()[0];
          ids_centros.value=List<dynamic>.from(datos.getCentrosConProyecto().map((x)=>{'id':x['id'],'c':minuscula(cliente['id'])==minuscula(x['id_cliente']) && ids_centros.value.where((y)=>minuscula(y['id'])==minuscula(x['id'])).toList()[0]['c'],'s':minuscula(cliente['id'])==minuscula(x['id_cliente'])}));
          //datos.setFiltrado("${datos.clientes.where((x)=>minuscula(x['id'])==minuscula(cliente['id'])).toList()[0]['nombre']}${ids_centros.value.where((x)=>x['c']).isNotEmpty?' > ${datos.centros.where((x)=>minuscula(x['id'])==minuscula(ids_centros.value.where((y)=>y['c']).toList()[0]['id'])).toList()[0]['nombre']}':''}");
        }
        else{
          ids_centros.value=datos.getCentrosConProyecto().map((x)=>{'id':x['id'],'c':false,'s':true}).toList();
        }
      });
    }
    if (ids_centros.value.length>datos.getCentrosConProyecto().length){
      dynamic centro=ids_centros.value.where((x)=>datos.getCentroConProyecto(x['id'])==null).toList()[0];
      if (ids_centros.value.where((x)=>x['c']).isNotEmpty){
        dynamic checkeado=ids_centros.value.where((x)=>x['c']).toList()[0];
        if (checkeado==centro){
          datos.setFiltrado('${datos.getClienteConProyecto(ids_clientes.value.where((x)=>x['c']).toList()[0]['id'])==null?'':datos.getClienteConProyecto(ids_clientes.value.where((x)=>x['c']).toList()[0]['id'])['nombre']}',nl: false);
        }
      }
      ids_centros.value.remove(centro);
    }
    if (ids_clientes.value.length>datos.getClientesConProyecto().length){
      dynamic cliente=ids_clientes.value.where((x)=>datos.getClienteConProyecto(x['id'])==null).toList()[0];
      ids_clientes.value.remove(cliente);
      ids_clientes.value=List.from(ids_clientes.value);
    }
    if (ids_clientes.value.length<datos.getClientesConProyecto().length){
      dynamic checkeado;
      if (ids_clientes.value.where((x)=>x['c']).isNotEmpty){
        checkeado=ids_clientes.value.where((x)=>x['c']).toList()[0];
      }
      ids_clientes.value=List<dynamic>.from(datos.getClientesConProyecto().map((x)=>{'id':x['id'],'c':checkeado!=null && minuscula(checkeado['id'])==minuscula(x['id']),'s':true}));
    }
    if (ids_centros.value.length<datos.getCentrosConProyecto().length){
      dynamic checkeado;
      if (ids_centros.value.where((x)=>x['c']).isNotEmpty){
        checkeado=ids_centros.value.where((x)=>x['c']).toList()[0];
      }
      ids_centros.value=List<dynamic>.from(datos.getCentrosConProyecto().map((x)=>{'id':x['id'],'c':checkeado!=null && minuscula(checkeado['id'])==minuscula(x['id']),'s':ids_clientes.value.where((y)=>y['c']).isEmpty || minuscula(ids_clientes.value.where((y)=>y['c']).toList()[0]['id'])==minuscula(x['id_cliente'])}));
    }
    if (ids_clientes.value.where((x)=>x['c']).isNotEmpty){
      dynamic cliente=ids_clientes.value.where((x)=>x['c']).toList()[0];
      dynamic centro;
      if (ids_centros.value.where((x)=>x['c']).isNotEmpty){
        centro=ids_centros.value.where((x)=>x['c']).toList()[0];
      }
      datos.setFiltrado('${datos.getCliente(cliente['id'])['nombre']}${centro!=null?' > ${datos.getCentro(centro['id'])['nombre']}':''}',nl:false);
    }
    proyectos.sort((x,y)=>y['inicio'].toString().compareTo(x['inicio']));
    proyectos.sort((x,y)=>getFechaTexto(datos.getUltimoRegistro(y)['inicio']).compareTo(getFechaTexto(datos.getUltimoRegistro(x)['inicio'])));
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
          if (ids_centros.value.where((x)=>!x['s']).isNotEmpty)
            TextButton(onPressed: (){showCentros();}, style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(dark),foregroundColor:  WidgetStatePropertyAll(gold)), child: Text("CENTROS")),
          if (ids_centros.value.where((x)=>x['c']).isNotEmpty)
            IconButton(onPressed: (){datos.setFiltrado('${datos.clientes.where((x)=>minuscula(x['id'])==minuscula(ids_clientes.value.where((y)=>y['c']).toList()[0]['id'])).toList()[0]['nombre']}');setState((){ids_centros.value=List<dynamic>.from(datos.getCentrosConProyecto().map((x)=>{'id':x['id'],'c':false,'s':ids_clientes.value.where((y)=>y['c'] && minuscula(y['id'])==minuscula(x['id_cliente'])).isNotEmpty}));});}, icon: Icon(Icons.close),style: ButtonStyle(iconSize: WidgetStatePropertyAll(15),backgroundColor: WidgetStatePropertyAll(Color.fromARGB(0, 0, 0, 0)),iconColor: WidgetStatePropertyAll(gold)),)
        ],
      ),
      body: ValueListenableBuilder(valueListenable: p, builder: (context,sincronizado,_){
        return column(expand: true,border_top: true,spacing: 15,List<Item>.from(mostrables.map((x)=>
          Item(key: keys[mostrables.indexOf(x)],selected: p.value==x,finished: datos.proyecto_terminado(x),(){seleccionar(x);}, x['nombre'], 
            Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
            text('${datos.getClienteByProyecto(x)['nombre']} - ${datos.getCentroByProyecto(x)['nombre']}',color: p.value==x?black:datos.proyecto_terminado(x)?light:cyanAccent,subrayado: true),
            text('Fecha de creación: ${getStrFechaSinSegundos(getTextoFecha2(DateTime.parse(x['inicio'])))}',color: p.value==x?black:datos.proyecto_terminado(x)?light:cyanAccent),
            if(!datos.proyecto_terminado(x))
            text('Fecha de registro: ${getStrFechaSinSegundos(datos.getRegistroSinTerminar(x)['inicio'])}',color: p.value==x?black:cyanAccent),
            ElevatedButton(onPressed: (){showDescripcion(x);},style: datos.proyecto_terminado(x)?bsgold(padding: padding_botones):bscyan(padding: padding_botones), child: Text("Descripción")),
          ],))
        )));
      }),
      bottomNavigationBar: Container(padding: EdgeInsets.all(5),height: 60,decoration: BoxDecoration(color: dark3,border: BoxBorder.fromLTRB(top: BorderSide(color: light))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
          Row(spacing: 10,children:[
            ElevatedButton(onPressed: (){showF(inicio,DateTime(2000),fin,(d){setState((){inicio=d;});});}, child: Text(getFechaTextoDia(getTextoFecha2(inicio)))),
            ElevatedButton(onPressed: (){showF(fin,inicio,DateTime.now(),(d){setState((){fin=d;});});}, child: Text(getFechaTextoDia(getTextoFecha2(fin)))),
          ]),
          IconButton(onPressed: (){add();}, icon: Icon(Icons.add))
        ],),
      ),
    );
  }
}