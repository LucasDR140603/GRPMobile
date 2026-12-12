import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:grp/variables.dart';

class Input extends StatefulWidget {
  final String value;
  final String label;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final bool obscure;
  final int max;
  final TextInputType tipo;
  final int flex;
  final TextCapitalization? capitalizacion;
  const Input({super.key,this.value="",this.label="",this.controller,this.onChanged,this.obscure=false,this.max=-1,this.tipo=TextInputType.name,this.flex=1,this.capitalizacion});

  @override
  State<Input> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Input> {
  late TextEditingController controller=widget.controller ?? TextEditingController(text: widget.value);
  bool obscure2=true;
  @override
  Widget build(BuildContext context) {
    return Flexible(flex:widget.flex,child:TextField(
      cursorColor: gold,
      controller: controller,
      minLines: 1,
      keyboardType:widget.obscure?TextInputType.visiblePassword:widget.tipo,
      textCapitalization: widget.capitalizacion ?? (widget.obscure || [TextInputType.number,TextInputType.numberWithOptions(decimal: true),TextInputType.numberWithOptions(),TextInputType.phone,TextInputType.emailAddress].contains(widget.tipo) ? TextCapitalization.none : TextCapitalization.sentences),
      maxLength: widget.max==-1?null:widget.max,
      obscureText: widget.obscure && obscure2,
      maxLines: [TextInputType.number,TextInputType.numberWithOptions(decimal: true),TextInputType.phone,TextInputType.emailAddress].contains(widget.tipo)? 1 : (widget.obscure ? 1 : 5),
      onChanged: widget.onChanged,
      style: TextStyle(color: gold),
      decoration: InputDecoration(
        labelText: widget.label.isEmpty?null:widget.label,
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: lightgold)
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: gold)
        ),
        suffixIcon: widget.obscure?IconButton(style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Color.fromARGB(0, 0, 0, 0))),onPressed: (){setState((){obscure2=!obscure2;});}, icon: Icon(obscure2?Icons.visibility:Icons.visibility_off,color: gold,)):null
      ),
    ));
  }
}