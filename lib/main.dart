import 'package:flutter/material.dart';
import 'package:grp/centros.dart';
import 'package:grp/clientes.dart';
import 'package:grp/datos.dart';
import 'package:grp/datosusuario.dart';
import 'package:grp/login.dart';
import 'package:grp/proyectos.dart';
import 'package:grp/refreshbutton.dart';
import 'package:grp/register.dart';
import 'package:grp/registros.dart';
import 'package:grp/tockenservice.dart';
import 'package:grp/usuarios.dart';
import 'package:grp/variables.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await TokenService.init();
  Datos datos=Datos();
  await datos.init();
  runApp(
    ChangeNotifierProvider(
      create: (_)=>datos,
      child: const MyApp()
    )
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState()=>_MyWidgetState();
}

class _MyWidgetState extends State<MyApp> {
  List<String> titulos=[];
  List<Widget> paginas=[];
  PageController pageController=PageController();
  ValueNotifier<String> titulo=ValueNotifier('');
  String titulo_datos_usuario='Datos de Usuario';
  String titulo_cerrar_sesion='Cerrar Sesión';
  bool sesion=false;
  bool changingfrommenu=false;
  dynamic usuario;
  @override
  void initState() {
    super.initState();
  }
  void setPage(String value){
    if (value!=titulo.value){
      changingfrommenu=true;
      titulo.value=value;
      if (value!=titulo_datos_usuario && (titulos.indexOf(value)>0 || usuario==null)){
        try{
          pageController.jumpToPage(titulos.indexOf(value)-(usuario==null?0:1));
        }
        catch(ex){
          changingfrommenu=false;
          pageController=PageController(initialPage: titulos.indexOf(value)-(usuario==null?0:1));
        }
      }
    }
  }
  void setTitle(int value){
    if (changingfrommenu){
      changingfrommenu=false;
      return;
    }
    titulo.value=titulos[value+(usuario==null?0:1)];
  }
  @override
  Widget build(BuildContext context) {
    final d = context.watch<Datos>();
    usuario=d.usuario;
    titulos=usuario==null?['Iniciar Sesión','Registrar']:['Registros','Proyectos','Centros','Clientes',if(usuario['administrador'])...['Usuarios']];
    paginas=usuario==null?[Login(),Register()]:[Registros(),Proyectos(),Centros(),Clientes(),if(usuario['administrador'])...[Usuarios()]];
    if (titulo.value==''){
      titulo.addListener((){
        if (d.filtrado.value.isNotEmpty){
          d.setFiltrado('',nl: false);
        }
      });
    }
    if (sesion!=(usuario!=null) || titulo.value==''){
      setPage(titulos[0]);
    }
    sesion=usuario!=null;
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            title: Stack(alignment: Alignment.centerLeft,children: [
              ValueListenableBuilder(valueListenable: titulo, builder: (context,sincronizado,_){
                return Text(titulo.value,style: TextStyle(color: black,fontSize: 20),);
              }),
              Column(crossAxisAlignment: CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children: [
                SizedBox(height: 40,),
                ValueListenableBuilder(valueListenable: d.filtrado, builder: (context,s,_){
                  return Text(d.filtrado.value,style: TextStyle(fontSize: 12,color: black),);
                })
              ],)
            ],),
            actions: [
              if (usuario!=null)
                  RefreshButton(onPressed: (){d.refrescar();},),
              if (usuario!=null)
                PopupMenuButton<String>(
                  padding: EdgeInsetsGeometry.fromLTRB(5, 5, 5, 5),
                  icon: Row(spacing: 10,children:[Text(usuario['nick'],style: TextStyle(color: Colors.black),),ClipRRect(borderRadius: BorderRadius.circular(2000),child: SizedBox(width: 45,height: 45,child:d.perfil==null?Image.asset("assets/img/ic_user.png",fit: BoxFit.cover,):Image.memory(fit:BoxFit.cover,d.perfil!)))]),
                  onSelected:(value)=>{
                    if (value==titulo_datos_usuario){
                      setPage(titulo_datos_usuario)
                    }
                    else if (value==titulo_cerrar_sesion){
                      Future.delayed(Duration(milliseconds: 500),(){
                        d.logout();
                      }),
                    }
                  },
                  itemBuilder:(context)=>[
                    PopupMenuItem(value:titulo_datos_usuario,child: Text(titulo_datos_usuario)),
                    PopupMenuItem(value:titulo_cerrar_sesion,child: Text(titulo_cerrar_sesion)),
                  ]
                ),
              PopupMenuButton<String>(
                onSelected: setPage,
                itemBuilder: (context)=>List<PopupMenuItem<String>>.from(titulos.map((x)=>PopupMenuItem<String>(value: x,child: Text(x))))
              )
            ],
          ),
          body:context.watch<Datos>().cargando?Center(child: CircularProgressIndicator(),):ValueListenableBuilder<String>(valueListenable: titulo, builder: (context,sincronizado,_){
            return PopScope(canPop: titulo.value==titulos[0],onPopInvokedWithResult: (b,d){setPage(titulos[0]);},child: 
              titulo.value==titulo_datos_usuario && usuario!=null?DatosUsuario():titulo.value==titulos[0] && usuario!=null?paginas[0]:PageView(controller: pageController,onPageChanged: setTitle,children: paginas.sublist(usuario==null?0:1))
            );
          })
        )
      )
    );
  }
}