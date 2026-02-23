import 'package:flutter/material.dart';
import 'package:grp/input.dart';
import 'package:grp/variables.dart';

class AddEditCliente extends StatefulWidget {
  final dynamic cliente;
  final bool actualizacion;
  const AddEditCliente({super.key,this.cliente,this.actualizacion=false});

  @override
  State<AddEditCliente> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<AddEditCliente> {
  late bool actualizacion=widget.actualizacion;
  late dynamic cliente=widget.cliente;
  String nombre="";
  setValores()async{
    if (vacio(nombre)){
      error(context, 'Nombre obligatorio');
    }
    else{
      cliente['nombre']=nombre;
      var accion=actualizacion?api.put:api.post;
      try{
        await accion('Clientes',data:cliente);
        Navigator.of(context).pop();
      }
      catch(e){
        error(context,'Cliente ya existente');
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    if (nombre.isEmpty){
      nombre=cliente['nombre'];
    }
    return column(ph: 0,[column(barra: true,maxHeight: 500,spacing: 10,ph: 0,[
      Input(value: nombre,label: "Nombre",onChanged: (s){nombre=s;}),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
        TextButton(onPressed: (){Navigator.of(context).pop();}, child: Text("Cancelar")),
        TextButton(onPressed: (){setValores();}, child: Text("Confirmar")),
      ],)
    ]);
  }
}