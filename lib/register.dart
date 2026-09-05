import 'package:flutter/material.dart';
import 'package:grp/datos.dart';
import 'package:grp/input.dart';
import 'package:grp/variables.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:provider/provider.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Register> {
  String nombre="";
  String apellido1="";
  String apellido2="";
  String nick="";
  String clave="";
  String clave_repe="";
  String email="";
  String telefono="+34";
  Datos? datos;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    datos=context.read<Datos>();
  }
  @override
  Widget build(BuildContext context) {
    return column([
      Input(label: "Nombre",onChanged: (s){nombre=s;},),
      Input(label: "1º Apellido",onChanged: (s){apellido1=s;},),
      Input(label: "2º Apellido",onChanged: (s){apellido2=s;},),
      Input(label: "Nick",onChanged: (s){nick=s;},),
      Input(label: "Contraseña",obscure: true,onChanged: (s){clave=s;},),
      Input(label: "Repetir Contraseña",obscure: true,onChanged: (s){clave_repe=s;},),
      Input(label: "Email",tipo: TextInputType.emailAddress,onChanged: (s){email=s;},),
      IntlPhoneField(style: TextStyle(color: gold),cursorColor: gold,decoration: InputDecoration(labelText: 'Nº',enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: lightgold)
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: gold)
        ),),initialValue: telefono,onChanged: (phone) {
          print(phone.completeNumber);
          telefono=phone.completeNumber;
          print(comprobar_telefono(telefono));
        },),
      TextButton(onPressed: (){datos!.registrar(context,nombre,apellido1,apellido2,nick,clave,clave_repe,email,telefono);}, child: Text("Registrar"))
    ]);
  }
}