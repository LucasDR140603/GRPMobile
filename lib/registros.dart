import 'package:flutter/material.dart';
import 'package:grp/addeditregistro.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:grp/item.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'variables.dart';
class Registros extends StatefulWidget {
  const Registros({super.key});

  @override
  State<Registros> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Registros> {
  ValueNotifier<dynamic> r=ValueNotifier(null);
  List<GlobalKey<ItemState>> keys=[];
  DateTime inicio=getFechaActual();
  DateTime fin=getFechaActual();
  List<String> textos_duraciones=["Día","Semana","Mes","Año"];
  String duracion_actual="";
  List<String> dias_semana=["Lunes","Martes","Miércoles","Jueves","Viernes","Sábado","Domingo",];
  List<String> meses=["Enero","Febrero","Marzo","Abril","Mayo","Junio","Julio","Agosto","Septiembre","Octubre","Noviembre","Diciembre",];
  List<dynamic> registros=[];
  List<dynamic> mostrables=[];
  bool dentro_intervalo(dynamic x){
    DateTime f=getFecha(x['inicio']);
    return inicio.compareTo(f)<=0 && fin.compareTo(getFecha0(f))>=0;
  }
  bool mostrable(dynamic x){
    return (x['fin']==null && fin.compareTo(getFecha0(getFecha(x['inicio'])))>=0) || (x['fin']!=null && dentro_intervalo(x));
  }
  int getDiasAnho(int posicion){
    int anho=inicio.year+posicion;
    bool bisiesto=anho%4==0 && !(anho%100==0 && anho%400!=0);
    return bisiesto?366:365;
  }
  int getDiasMes(int posicion){
    int mes=inicio.month+posicion;
    if (mes==0){
      mes=12;
    }
    else if (mes==13){
      mes=1;
    }
    int anho=inicio.year;
    bool bisiesto=anho%4==0 && !(anho%100==0 && anho%400!=0);
    return mes==2?bisiesto?29:28:(mes%2==1 && mes<=7) || (mes%2==0 && mes>7)?31:30;
  }
  int getDiasMesDeterminado(int mes){
    if (mes==0){
      mes=12;
    }
    else if (mes==13){
      mes=1;
    }
    int anho=inicio.year;
    bool bisiesto=anho%4==0 && !(anho%100==0 && anho%400!=0);
    return mes==2?bisiesto?29:28:(mes%2==1 && mes<=7) || (mes%2==0 && mes>7)?31:30;
  }
  int getDuracion(int posicion){
    int dias=0;
    switch (textos_duraciones.indexOf(duracion_actual)){
      case 0:
        dias=1;
        break;
      case 1:
        dias=7;
        break;
      case 2:
        dias=getDiasMes(posicion);
        break;
      case 3:
        dias=getDiasAnho(posicion);
        break;
    }
    return dias;
  }
  Duration getDuration(dynamic x){
    return getFecha(x['fin']).difference(getFecha(x['inicio']));
  }
  void setDia(){
    showDatePicker(context: context,initialDate: inicio, firstDate: DateTime(2000), lastDate: DateTime(inicio.year,12,31),).then((date)=>{
      setState((){
        if (date!=null){
          inicio=date;
          fin=date;
        }
      })
    });
  }
  @override
  void initState() {
    super.initState();
  }
  bool terminado(dynamic x){
    return x['fin']!=null;
  }
  double padding_botones=10;
  DateTime restar(DateTime fecha,int position){
    DateTime fecha0=DateTime(fecha.year,fecha.month,fecha.day);
    DateTime nueva=fecha0.subtract(Duration(days:getDuracion(position)));
    if (nueva.hour!=0){
      nueva=nueva.subtract(Duration(hours: nueva.hour));
      if (fecha0.difference(nueva).inHours>getDuracion(position)*24){
        nueva=DateTime(nueva.year,nueva.month,nueva.day);
      }
    }
    return nueva;
  }
  DateTime sumar(DateTime fecha,int position){
    DateTime fecha0=DateTime(fecha.year,fecha.month,fecha.day);
    DateTime nueva=fecha0.add(Duration(days: getDuracion(position)));
    if(nueva.hour!=0){
      nueva=nueva.subtract(Duration(hours: nueva.hour));
      if (fecha0.difference(nueva).inHours<getDuracion(position)*24){
        nueva=nueva.add(Duration(days:1));
      }
    }
    return nueva;
  }
  void showDuraciones(){
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Duraciones"),
        content: column(List<Widget>.from(textos_duraciones.map((x)=>ListTile(title: Text(x),onTap: (){setState((){
          duracion_actual=x;
          DateTime actual=DateTime.now();
          int inicio_dia=duracion_actual=="Día"?actual.day:duracion_actual=="Semana"?actual.subtract(Duration(days: actual.weekday-1)).day:1;
          int fin_dia=duracion_actual=="Día"?actual.day:duracion_actual=="Semana"?actual.add(Duration(days: 7-actual.weekday)).day:duracion_actual=="Mes"?getDiasMes(0):31;
          int inicio_mes=duracion_actual=="Año"?1:duracion_actual=="Semana" && actual.day<(actual.weekday)?actual.month-1:actual.month;
          int fin_mes=duracion_actual=="Año"?12:duracion_actual=="Semana" && actual.day+(7-actual.weekday)>getDiasMesDeterminado(actual.month)?actual.month+1:actual.month;
          int anho=actual.year;
          inicio=DateTime(anho,inicio_mes,inicio_dia);
          fin=DateTime(anho,fin_mes,fin_dia);
          Navigator.of(context).pop();
        });},)))),
      );
    });
  }
  Map<String,dynamic> getRegistroApi(dynamic x){
    return {
      "id":x['id'],
      "id_proyecto":x['id_proyecto'],
      "inicio":getFechaTexto(x['inicio']),
      "fin":x['fin']==null?null:getFechaTexto(x['fin']),
      "descripcion":x['descripcion'],
      "observaciones":x['observaciones'],
      "id_usuario":x['id_usuario']
    };
  }
  void showDescripcion(dynamic x){
    String descripcion=x['descripcion']??"";
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Descripción"),
        content: Input(value: descripcion,label: "Descripción",onChanged: (s){descripcion=s;},tipo: TextInputType.multiline,),
        actions: [
          TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
          TextButton(onPressed: (){Navigator.of(context).pop();x['descripcion']=vacio(descripcion)?null:descripcion;api.put('Registros',data: getRegistroApi(x));}, child: Text("Confirmar")),
        ],
      );
    });
  }
  void showObservaciones(dynamic x){
    String observaciones=x['observaciones']??"";
    TextEditingController controlador=TextEditingController(text: observaciones);
    showDialog(context: context, builder: (BuildContext context){
        return AlertDialog(
          title: Text("Observaciones"),
          content: column([
            Input(controller: controlador,value: observaciones,label: "Observaciones",onChanged: (s){observaciones=s;},tipo: TextInputType.multiline,),
            ElevatedButton(onPressed: (){
              showDialog(context: context, builder: (BuildContext context){
                return AlertDialog(
                  title: Text("Historial de Observaciones"),
                  content: ValueListenableBuilder(valueListenable: context.watch<Datos>().lista_observaciones, builder: (context,sincronizada,_){
                    return column(barra: true,maxHeight: 200,List<Widget>.from(sincronizada.map((x)=>
                      ListTile(onTap: (){Navigator.of(context).pop();observaciones=x;controlador.text=x;},title: Text(x),)
                    )));
                  }) 
                );
              });
            }, child: Text("Historial"))
          ]),
          actions: [
            TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
            TextButton(onPressed: (){Navigator.of(context).pop();x['observaciones']=vacio(observaciones)?null:observaciones;api.put('Registros',data: getRegistroApi(x));}, child: Text("Confirmar")),
          ],
        );
    });
  }
  void showGastos(dynamic x){
    var datos=context.read<Datos>();
    dynamic gasto=datos.getGasto(x);
    TextEditingController c_km=TextEditingController(text: gasto['km'].toString());
    TextEditingController c_desplazamiento=TextEditingController(text: gasto['desplazamiento'].toString());
    TextEditingController c_manutencion=TextEditingController(text: gasto['manutencion'].toString());
    TextEditingController c_alojamiento=TextEditingController(text: gasto['alojamiento'].toString());
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Gastos"),
        content: column(ph: 0,[
          Input(controller: c_km,value: gasto['km'].toString(),label: "Km",onChanged: (s){gasto['km']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
          Input(controller: c_desplazamiento,value: gasto['desplazamiento'].toString(),label: "Desplazamiento",onChanged: (s){gasto['desplazamiento']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
          Input(controller: c_manutencion,value: gasto['manutencion'].toString(),label: "Manutencion",onChanged: (s){gasto['manutencion']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
          Input(controller: c_alojamiento,value: gasto['alojamiento'].toString(),label: "Alojamiento",onChanged: (s){gasto['alojamiento']=double.parse("0${s}".replaceAll(',', '.').replaceAll('-', ''));},tipo: TextInputType.numberWithOptions(),),
          ElevatedButton(onPressed: (){
            showDialog(context: context, builder: (BuildContext context){
              return AlertDialog(
                title: Text("Historial de Gastos"),
                content: ValueListenableBuilder(valueListenable: context.watch<Datos>().lista_gastos, builder: (context,sincronizada,_){
                return scroller(ph: 0,DataTable(
                  columnSpacing: 5,
                  horizontalMargin: 0,
                  showCheckboxColumn: false,
                  columns: [DataColumn(label: Text("Km")),DataColumn(label:Text("Desplazamiento")),DataColumn(label:Text("Manutención")),DataColumn(label:Text("Alojamiento"))],
                  rows: List<DataRow>.from(sincronizada.map((e)=>(DataRow(onSelectChanged: (b){Navigator.of(context).pop();
                      gasto['km']=e['km'];
                      gasto['desplazamiento']=e['desplazamiento'];
                      gasto['manutencion']=e['manutencion'];
                      gasto['alojamiento']=e['alojamiento'];
                      c_km.text=gasto['km'].toString();
                      c_desplazamiento.text=gasto['desplazamiento'].toString();
                      c_manutencion.text=gasto['manutencion'].toString();
                      c_alojamiento.text=gasto['alojamiento'].toString();
                  },cells: [
                    DataCell(Text(e['km'].toString())),
                    DataCell(Text(e['desplazamiento'].toString())),
                    DataCell(Text(e['manutencion'].toString())),
                    DataCell(Text(e['alojamiento'].toString())),
                  ]))))
                ));
                }) 
              );
            });
          }, child: Text("Historial"))
        ]),
        actions: [
          TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
          TextButton(onPressed: (){Navigator.of(context).pop();api.post('Gastos',data:gasto);}, child: Text("Confirmar")),
        ],
      );
    }); 
  }
  void terminar(x){
    dynamic r_api=getRegistroApi(x);
    r_api['fin']=getFechaTexto(getTextoFecha2(DateTime.now()));
    api.put('Registros',data:r_api);
  }
  void borrar(x){
    api.delete('Registros/${x['id']}');
  }
  add(){
    DateTime actual=DateTime.now();
    bool hay_registros=registros.isNotEmpty;
    var d=context.read<Datos>();
    List<dynamic> clientes=d.clientes;
    List<dynamic> centros=d.centros;
    List<dynamic> proyectos=d.proyectos;
    dynamic usuario=d.usuario;
    Map<String,dynamic> nuevo={
      "id":Uuid().v4(),
      "cliente":hay_registros?registros[0]['cliente']:clientes[0]['nombre'],
      "centro":hay_registros?registros[0]['centro']:centros[0]['nombre'],
      "proyecto":hay_registros?registros[0]['proyecto']:proyectos[0]['nombre'],
      "id_cliente":hay_registros?registros[0]['id_cliente']:clientes[0]['id'],
      "id_centro":hay_registros?registros[0]['id_centro']:centros[0]['id'],
      "id_proyecto":hay_registros?registros[0]['id_proyecto']:proyectos[0]['id'],
      "usuario":usuario['nick'],
      "id_usuario":usuario['id'],
      "inicio": "${inicio.day.toString().padLeft(2,"0")}/${inicio.month.toString().padLeft(2,"0")}/${inicio.year} ${inicio.compareTo(getFecha0(actual))<0 && registros.where((x)=>getFecha0(getFecha(x['inicio']))==inicio && x['fin']!=null).toList().isNotEmpty?getHora(getFecha(registros.where((x)=>getFecha0(getFecha(x['inicio']))==inicio && x['fin']!=null).toList()[0]['fin'])):getHora(actual)}",
      "fin":inicio.compareTo(getFecha0(actual))<0?"${inicio.day.toString().padLeft(2,"0")}/${inicio.month.toString().padLeft(2,"0")}/${inicio.year} ${registros.where((x)=>getFecha0(getFecha(x['inicio']))==inicio && x['fin']!=null).toList().isNotEmpty?getHora(getFecha(registros.where((x)=>getFecha0(getFecha(x['inicio']))==inicio && x['fin']!=null).toList()[0]['fin'])):getHora(actual)}":null,
      "descripcion":null,
      "observaciones":null,
    };
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Añadir Registro"),
        content: AddEditRegistro(registro: nuevo),
      );
    });
  }
  void edit(dynamic x){
    showDialog(barrierDismissible: false,context: context, builder: (BuildContext context){
      return AlertDialog(
        title: Text("Editar Registro"),
        content: AddEditRegistro(registro: x, actualizacion: true,),
      );
    });
  }
  void seleccionar(dynamic x){
    bool mover=false;
    r.value=x;
    showDialog(context: context, builder: (BuildContext context){
      return AlertDialog(
        content: column([
          if(!terminado(x))
          ListTile(title: Text("Terminar"),onTap: (){Navigator.of(context).pop();terminar(x);},),
          ListTile(title: Text("Editar"),onTap:(){Navigator.of(context).pop();edit(x);}),
          ListTile(title: Text("Borrar"),onTap:(){Navigator.of(context).pop();mover=true;}),
        ]),
      );
    }).then((value){
        r.value=null;
        if (mover){
          keys[mostrables.indexOf(x)].currentState!.mover().then((res){
            borrar(x);
          });
        }
    },);
  }
  
  @override
  Widget build(BuildContext context) {
    if (duracion_actual==""){
      duracion_actual=textos_duraciones[0];
    }
    var datos=context.watch<Datos>();
    registros=datos.registros;
    mostrables=registros.where((x)=>mostrable(x)).toList();
    keys=List<GlobalKey<ItemState>>.generate(mostrables.length,(i)=>GlobalKey<ItemState>());
    Widget child=ValueListenableBuilder(valueListenable: r, builder: (context,sincronizado,_){
      return column(expand:true,border_top: true,spacing: 15,[...List<Item>.from(mostrables.map((x)=>
        Item(key: keys[mostrables.indexOf(x)],finished:terminado(x),selected: r.value==x,(){seleccionar(x);},x['proyecto'],
        Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
          text('${x['cliente']} - ${x['centro']}',color: r.value==x?black:terminado(x)?light:cyanAccent,subrayado: true),
          text(getStrFechaSinSegundos(x['inicio'])+(terminado(x)?' - ${getStrFechaSinSegundos(x['fin'])}':''),color: r.value==x?black:terminado(x)?light:cyanAccent),
          text('Duración: ${terminado(x)?getHorasMinutos(getFecha(x['fin']).difference(getFecha(x['inicio']))):'En Curso'}',color: r.value==x?black:terminado(x)?light:cyanAccent),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
            ElevatedButton(onPressed: (){showDescripcion(x);},style: terminado(x)?bsgold(padding: padding_botones):bscyan(padding: padding_botones), child: Row(spacing: 2.5,children:[Text("Desc."),Icon(x['descripcion']==null?Icons.chat_bubble_outline:Icons.message)])),
            ElevatedButton(onPressed: (){showObservaciones(x);},style: terminado(x)?bsgold(padding: padding_botones):bscyan(padding: padding_botones), child: Row(spacing: 2.5,children:[Text("Obs."),Icon(x['observaciones']==null?Icons.chat_bubble_outline:Icons.message)])),
            ElevatedButton(onPressed: (){showGastos(x);},style: terminado(x)?bsgold(padding: padding_botones):bscyan(padding: padding_botones), child: Row(spacing: 2.5,children:[Text("Gast."),Icon(!datos.contieneGastos(x)?Icons.chat_bubble_outline:Icons.message)]))
          ],)
        ],)
        )
      )),SizedBox(height: 60,)]);
    }); 
    return Scaffold(
      appBar: AppBar(actionsPadding: EdgeInsets.all(10),backgroundColor: dark,foregroundColor: gold,surfaceTintColor: dark,
          title: Text("Total: ${mostrables.where((x)=>terminado(x)).isNotEmpty?getHorasMinutos(List<Duration>.from(mostrables.where((x)=>x['fin']!=null).map((x)=>getDuration(x))).reduce((value,element)=>(value+element))):'0:00'}"),
          actions: [
            //Text('${getTextoFecha2(inicio)} - ${getTextoFecha2(fin)}    '),
            //Text('${datos.gastos.length} '),
              duracion_actual=="Día"?
              ElevatedButton(style: ButtonStyle(shadowColor: WidgetStatePropertyAll(transparent),backgroundColor: WidgetStatePropertyAll(transparent),padding: WidgetStatePropertyAll(EdgeInsets.zero)),onPressed: (){setDia();},child:Text('${dias_semana[inicio.weekday-1]} ${getFechaTextoDia(getTextoFecha2(inicio))}'))
              :duracion_actual=="Semana"?
              ElevatedButton(style: ButtonStyle(shadowColor: WidgetStatePropertyAll(transparent),backgroundColor: WidgetStatePropertyAll(transparent),padding: WidgetStatePropertyAll(EdgeInsets.zero)),onPressed:(){},child:Text('${getFechaTextoDia(getTextoFecha2(inicio))} - ${getFechaTextoDia(getTextoFecha2(fin))}'))
              :duracion_actual=="Mes"?
              ElevatedButton(style: ButtonStyle(shadowColor: WidgetStatePropertyAll(transparent),backgroundColor: WidgetStatePropertyAll(transparent),padding: WidgetStatePropertyAll(EdgeInsets.zero)),onPressed: (){},child:Text('${meses[inicio.month-1]} ${inicio.year}'))
              :ElevatedButton(style: ButtonStyle(shadowColor: WidgetStatePropertyAll(transparent),backgroundColor: WidgetStatePropertyAll(transparent),padding: WidgetStatePropertyAll(EdgeInsets.zero)),onPressed: (){},child:Text('${inicio.year}'))
          ],
        ),
      body: GestureDetector(
            onHorizontalDragEnd: (details)=>{
              if (details.primaryVelocity!=null){
                setState((){
                  if (details.primaryVelocity!>0){
                    fin=restar(fin,0);
                    inicio=restar(inicio,-1);
                  }
                  else if (details.primaryVelocity!<0){
                    fin=sumar(fin,1);
                    inicio=sumar(inicio,0);
                  }
                })
              }
            },
            child:child,
          ),
      floatingActionButton: FloatingActionButton(onPressed: (){add();},child: Icon(Icons.add)),
          bottomNavigationBar: Container(padding: EdgeInsets.all(5),height: 60,decoration: BoxDecoration(color: dark3,border: BoxBorder.fromLTRB(top: BorderSide(color: light))),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
              ElevatedButton(onPressed: (){setState((){
                fin=restar(fin,0);
                inicio=restar(inicio,-1);
              });}, child: Text("◄",style: TextStyle(fontSize: 20),)),
              ElevatedButton(onPressed: (){setState((){
                duracion_actual=textos_duraciones[0];
                inicio=getFechaActual();
                fin=getFechaActual();
              });},onLongPress: (){showDuraciones();}, child: Text(duracion_actual)),
              ElevatedButton(onPressed: (){setState((){
                fin=sumar(fin,1);
                inicio=sumar(inicio,0);
              });}, child: Text("►",style: TextStyle(fontSize: 20),))
          ],),
        ),
    );
  }
}