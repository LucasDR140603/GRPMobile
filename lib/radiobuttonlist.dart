import 'package:flutter/material.dart';
import 'input.dart';

class RadiobuttonList extends StatefulWidget {
  final List<dynamic>? lista;
  final ValueNotifier<List<dynamic>>? ids;
  final BuildContext? contexto;
  final Function(List<dynamic>,int)? actualizar;
  const RadiobuttonList({super.key,this.lista,this.ids,this.contexto,this.actualizar});

  @override
  State<RadiobuttonList> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<RadiobuttonList> {
  late Function(List<dynamic>,int) actualizar=widget.actualizar!;
  void check_radiobutton(int index){
    List<dynamic> ids=widget.ids!.value;
    for (int i=0; i<ids.length; i++){
      ids[i]['c']=i==index;
    }
    actualizar(ids,index);
  }
  String busqueda='';
  @override
  Widget build(BuildContext context){
    return ValueListenableBuilder(valueListenable: widget.ids!, builder: (context,sincronizados,_){
      return Column(mainAxisSize: MainAxisSize.min,children: [
      Container(constraints: BoxConstraints(maxHeight: widget.contexto!=null?MediaQuery.of(widget.contexto!).size.height-250:500),
      child: Column(mainAxisSize: MainAxisSize.min,
      children: [
        Input(label: "Buscar",value: busqueda,onChanged: (s){setState((){busqueda=s;});},),
        Container(constraints: BoxConstraints(maxHeight: 200),child:Scrollbar(thumbVisibility: true,child: SingleChildScrollView(child: Column(children:
        List<Widget>.from(widget.lista!.where((x)=>widget.ids!.value[widget.lista!.indexOf(x)]['s'] && x['nombre'].toString().contains(busqueda)).map((x)=>RadioMenuButton(value: x['id'], groupValue: widget.ids!.value.where((y)=>y['c'] && y['s']).toList().length==1?widget.ids!.value.where((y)=>y['c'] && y['s']).toList()[0]['id']:"todos", onChanged: (val){check_radiobutton(widget.lista!.indexOf(x));Navigator.of(context).pop();}, child: Text('${x['nombre']}'))),)
        ),)),)
    ]))],);
    });
  }
}