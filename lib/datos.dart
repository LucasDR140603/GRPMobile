import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:grp/socket.dart';
import 'package:grp/tockenservice.dart';
import 'package:grp/variables.dart';
import 'package:dio/dio.dart';
import 'package:socket_io_client/socket_io_client.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
class Datos extends ChangeNotifier{
  ValueNotifier<dynamic> _usuario=ValueNotifier(null);
  Socket? socket;
  Uint8List? perfil;
  bool sesion=false;
  bool cargando=false;
  ValueNotifier<List<dynamic>> _usuarios=ValueNotifier([]);
  ValueNotifier<List<dynamic>> _clientes=ValueNotifier([]);
  ValueNotifier<List<dynamic>> _centros=ValueNotifier([]);
  ValueNotifier<List<dynamic>> _proyectos=ValueNotifier([]);
  ValueNotifier<List<dynamic>> _registros=ValueNotifier([]);
  ValueNotifier<List<dynamic>> _gastos=ValueNotifier([]);
  ValueNotifier<List<String>> lista_observaciones=ValueNotifier([]);
  ValueNotifier<List<dynamic>> lista_gastos=ValueNotifier([]);
  ValueNotifier<String> filtrado=ValueNotifier("");
  void setFiltrado(String str,{bool nl=true}){
    filtrado.value=str;
    if (nl){
      notifyListeners();
    }
  }
  Future<void> init()async{
    _clientes.addListener((){
      if (_centros.value.where((x)=>_clientes.value.where((y)=>minuscula(y['id'])==minuscula(x['id_cliente'])).isEmpty).isNotEmpty){
        _centros.value=_centros.value.where((x)=>_clientes.value.where((y)=>minuscula(y['id'])==minuscula(x['id_cliente'])).isNotEmpty).toList();
        notifyListeners();
      }
    });
    _centros.addListener((){
      if (_proyectos.value.where((x)=>_centros.value.where((y)=>minuscula(y['id'])==minuscula(x['id_centro'])).isEmpty).isNotEmpty){
        _proyectos.value=_proyectos.value.where((x)=>_centros.value.where((y)=>minuscula(y['id'])==minuscula(x['id_centro'])).isNotEmpty).toList();
        notifyListeners();
      }
    });
    _proyectos.addListener((){
      if (_registros.value.where((x)=>_proyectos.value.where((y)=>minuscula(y['id'])==minuscula(x['id_proyecto'])).isEmpty).isNotEmpty){
        _registros.value=_registros.value.where((x)=>_proyectos.value.where((y)=>minuscula(y['id'])==minuscula(x['id_proyecto'])).isNotEmpty).toList();
        notifyListeners();
      }
    });
    _registros.addListener((){
      lista_observaciones.value=_registros.value.where((x)=>x['observaciones']!=null && _registros.value.where((y)=>_registros.value.indexOf(y)<_registros.value.indexOf(x) && y['observaciones']==x['observaciones']).isEmpty).map((x)=>x['observaciones'].toString()).toList();
      _gastos.value=_gastos.value.where((x)=>_registros.value.where((y)=>minuscula(y['id'])==minuscula(x['id_registro'])).isNotEmpty).toList();
      notifyListeners();
    });
    _gastos.addListener((){
      lista_gastos.value=_gastos.value.where((x)=>(gasto_total(x)>0) && _gastos.value.where((y)=>_gastos.value.indexOf(y)<_gastos.value.indexOf(x) && gasto_total(y)==gasto_total(x)).isEmpty).take(10).toList();
      notifyListeners();
    });
    _usuario.addListener((){
      if (_usuario.value!=null){
        if (_usuario.value['perfil']!=null){
          perfil=base64Decode(_usuario.value['perfil']);
          notifyListeners();
        }
        if (!sesion){
          SocketService.connect().then((res){
            socket=SocketService.socket;
            socket!.on('postusu',(data){
              insertar_usuario(data);
            });
            socket!.on('putusu',(data){
              if (_usuario.value['administrador']){
                _usuarios.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data['id']));
                if (data['operativo']){
                  insertar_usuario(data);            
                }
                else{
                  _usuarios.value=List.from(_usuarios.value);
                  notifyListeners();
                }
              }
              if (minuscula(data['id'])==minuscula(_usuario.value['id'])){
                if (data['operativo']){
                  _usuario.value={
                    ...data,
                    "perfil":_usuario.value['perfil']
                  };
                  notifyListeners();
                }
                else{
                  logout();
                }
              }
            });
            socket!.on('putperfil',(data){
              if (minuscula(data['id'])==minuscula(_usuario.value['id'])){
                _usuario.value={
                  ..._usuario.value,
                  "perfil":data['perfil']
                };
                notifyListeners();
              }
            });
            socket!.on('puttok',(data){
              TokenService.saveToken(data['token']);
              TokenService.saveRefreshToken(data['refreshToken']);
            });
            socket!.on('delusu',(data){
              if (_usuario.value['administrador']){
                _usuarios.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data));
                _usuarios.value=List.from(_usuarios.value);
                notifyListeners();
              } 
              if (minuscula(data)==minuscula(_usuario.value['id'])){
                logout();
              }
            });
            socket!.on('postcli',(data){
              insertar_cliente(data);
            });
            socket!.on('putcli',(data){
              _clientes.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data['id']));
              if (data['abierto']){
                _registros.value=_registros.value.map((x){
                  if(minuscula(x['id_cliente'])==minuscula(data['id'])){
                    x['cliente']=data['nombre'];
                  }
                  return x;
                }).toList();
                insertar_cliente(data);
              }
              else{
                _clientes.value=List.from(_clientes.value);
                notifyListeners();
              }
            });
            socket!.on('delcli',(data){
              _clientes.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data));
              _clientes.value=List.from(_clientes.value);
              notifyListeners();
            });
            socket!.on('postcen',(data){
              insertar_centro(data);
            });
            socket!.on('putcen',(data){
              _centros.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data['id']));
              if (data['abierto']){
                _registros.value=_registros.value.map((x){
                  if(minuscula(x['id_centro'])==minuscula(data['id'])){
                    x['cliente']=getClienteByCentro(data)['nombre'];
                    x['id_cliente']=data['id_cliente'];
                    x['centro']=data['nombre'];
                  }
                  return x;
                }).toList();
                insertar_centro(data);
              }
              else{
                _centros.value=List.from(_centros.value);
                notifyListeners();
              }
            });
            socket!.on('delcen',(data){
              _centros.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data));
              _centros.value=List.from(_centros.value);
              notifyListeners();
            });
            socket!.on('postpro',(data){
              insertar_proyecto(data);
            });
            socket!.on('putpro',(data){
              bool existencia=_proyectos.value.where((x)=>minuscula(x['id'])==minuscula(data['id'])).isNotEmpty;
              _proyectos.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data['id']));
              if (data['abierto']){
                _registros.value=_registros.value.map((x){
                  if(minuscula(x['id_proyecto'])==minuscula(data['id'])){
                    x['cliente']=getClienteByProyecto(data)['nombre'];
                    x['id_cliente']=getClienteByProyecto(data)['id'];
                    x['centro']=getCentroByProyecto(data)['nombre'];
                    x['id_centro']=data['id_centro'];
                    x['proyecto']=data['nombre'];
                  }
                  return x;
                }).toList();
                insertar_proyecto(data);
                if (!existencia){
                  api.get('Usuarios/${_usuario.value['id']}/${data['id']}/Registros/ccpu').then((res)=>{
                    _registros.value.addAll(List.castFrom(res.data)),
                    _registros.value.sort((x,y)=>getFechaTexto(y['inicio']).compareTo(getFechaTexto(x['inicio']))),
                    _registros.value=List.from(_registros.value),
                    notifyListeners()
                  });
                }
              }
              else{
                _proyectos.value=List.from(_proyectos.value);
                notifyListeners();
              }
            });
            socket!.on('delpro',(data){
              _proyectos.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data));
              _proyectos.value=List.from(_proyectos.value);
              notifyListeners();
            });
            socket!.on('postreg',(data){
              if (minuscula(data['id_usuario'])==minuscula(_usuario.value['id'])){
                insertar_registro(data);
              }
            });
            socket!.on('putreg',(data){
              if (minuscula(data['id_usuario'])==minuscula(_usuario.value['id'])){
                _registros.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data['id']));
                insertar_registro(data);
              }
            });
            socket!.on('delreg',(data){
              _registros.value.removeWhere((x)=>minuscula(x['id'])==minuscula(data));
              _registros.value=List.from(_registros.value);
              notifyListeners();
            });
            socket!.on('postgas',(data){
              _gastos.value.removeWhere((x)=>minuscula(x['id_registro'])==minuscula(data['id_registro']));
              _gastos.value.add(data);
              _gastos.value=List.from(_gastos.value);
              notifyListeners();
            });
            cargar_datos();
          });
        }
      }
      else{
        filtrado.value='';
        perfil=null;
        socket?.clearListeners();
        _usuarios.value=[];
        _clientes.value=[];
        _centros.value=[];
        _proyectos.value=[];
        _registros.value=[];
        _gastos.value=[];
        notifyListeners();
      }
      sesion=_usuario.value!=null;
      notifyListeners();
    });
    if (TokenService.refreshToken!=null){
      try{
        _usuario.value=(await api.post('Usuario')).data;
      }
      catch(ex){
        await TokenService.clear();
      }
    }
    notifyListeners();
  }
  Future<void> cargar_datos()async{
    cargando=true;
    notifyListeners();
    if (_usuario.value['administrador']){
      _usuarios.value=await getLista('Usuarios/sin-perfil');
    }
    _clientes.value=await getLista('Clientes');
    _centros.value=await getLista('Centros');
    _proyectos.value=await getLista('Proyectos/orden-cc');
    _registros.value=await getLista('Usuarios/${_usuario.value['id']}/Registros/ccpu');
    _gastos.value=await getLista('Usuarios/${_usuario.value['id']}/Gastos');
    cargando=false;
    notifyListeners();
  }
  Future<void> refrescar()async{
    cargando=true;
    filtrado.value='';
    notifyListeners();
    try{
      _usuario.value=(await api.post('Usuario')).data;
      await cargar_datos();
      notifyListeners();
    }
    catch(e){
      await logout();
      cargando=false;
      notifyListeners();
    }
  }
  void insertar_usuario(dynamic data){
    _usuarios.value.add(data);
    _usuarios.value.sort((x,y)=>minuscula(x['nick']).compareTo(minuscula(y['nick'])));
    _usuarios.value=List.from(_usuarios.value);
    notifyListeners();
  }
  void insertar_cliente(dynamic data){
    _clientes.value.add(data);
    _clientes.value.sort((x,y)=>minuscula(x['nombre']).compareTo(minuscula(y['nombre'])));
    _clientes.value=List.from(_clientes.value);
    notifyListeners();
  }
  void insertar_centro(dynamic data){
    _centros.value.add(data);
    _centros.value.sort((x,y)=>minuscula(x['nombre']).compareTo(minuscula(y['nombre'])));
    _centros.value.sort((x,y)=>minuscula(getClienteByCentro(x)['nombre']).compareTo(minuscula(getClienteByCentro(y)['nombre'])));
    _centros.value=List.from(_centros.value);
    notifyListeners();
  }
  void insertar_proyecto(dynamic data){
    _proyectos.value.add(data);
    _proyectos.value.sort((x,y)=>minuscula(x['nombre']).compareTo(minuscula(y['nombre'])));
    _proyectos.value.sort((x,y)=>minuscula(getCentroByProyecto(x)['nombre']).compareTo(minuscula(getCentroByProyecto(y)['nombre'])));
    _proyectos.value.sort((x,y)=>minuscula(getClienteByProyecto(x)['nombre']).compareTo(minuscula(getClienteByProyecto(y)['nombre'])));
    _proyectos.value=List.from(_proyectos.value);
    notifyListeners();
  }
  void insertar_registro(dynamic data){
    if (data['fin']==null && _registros.value.where((x)=>!terminado(x)).toList().isNotEmpty){
      dynamic sin_acabar=_registros.value.where((x)=>!terminado(x)).toList()[0];
      _registros.value.remove(sin_acabar);
      sin_acabar['fin']=getTextoFecha2(DateTime.now());
      _registros.value.add(sin_acabar);
    }
    _registros.value.add(data);
    _registros.value.sort((x,y)=>getFecha(y['inicio']).compareTo(getFecha(x['inicio'])));
    _registros.value=List.from(_registros.value);
    notifyListeners();
  }
  dynamic getClienteByCentro(dynamic x){
    return _clientes.value.where((y)=>minuscula(y['id'])==minuscula(x['id_cliente'])).toList()[0];
  }
  dynamic getCentroByProyecto(dynamic x){
    return _centros.value.where((y)=>minuscula(y['id'])==minuscula(x['id_centro'])).toList()[0];
  }
  dynamic getClienteByProyecto(dynamic x){
    return getClienteByCentro(getCentroByProyecto(x));
  }
  List<dynamic> getClientesConProyecto(){
    return _clientes.value.where((x)=>_centros.value.where((y)=>minuscula(y['id_cliente'])==minuscula(x['id']) && _proyectos.value.where((z)=>minuscula(z['id_centro'])==minuscula(y['id'])).isNotEmpty).isNotEmpty).toList();
  }
  List<dynamic> getCentrosConProyecto(){
    return _centros.value.where((x)=>_proyectos.value.where((y)=>minuscula(y['id_centro'])==minuscula(x['id'])).isNotEmpty).toList();
  }
  List<dynamic> getClientesConCentro(){
    return _clientes.value.where((x)=>_centros.value.where((y)=>minuscula(y['id_cliente'])==minuscula(x['id'])).isNotEmpty).toList();
  }
  bool terminado(dynamic x){
    return x['fin']!=null;
  }
  bool proyecto_terminado(dynamic x){
    return _registros.value.where((y)=>minuscula(y['id_proyecto'])==minuscula(x['id']) && y['fin']==null).toList().isEmpty;
  }
  dynamic getRegistroSinTerminar(dynamic x){
    return _registros.value.where((y)=>minuscula(y['id_proyecto'])==minuscula(x['id']) && y['fin']==null).toList()[0];
  }
  dynamic getUltimoRegistro(dynamic x){
    List<dynamic> lista=_registros.value.where((y)=>minuscula(y['id_proyecto'])==minuscula(x['id'])).toList();
    return lista.isEmpty?{"inicio":"00/00/0000 00:00","fin":"00/00/0000 00:00"}:lista[0];
  }
  
  Future<void> login(String user,String clave,BuildContext context)async{
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
    try{
      var data={'user':user,'clave':clave};
      var res=await api.post('Login',data: data);
      await TokenService.saveToken(res.data['token']);
      await TokenService.saveRefreshToken(res.data['refreshToken']);
      _usuario.value=(await api.post('Usuario')).data;
      notifyListeners();
      Navigator.of(context, rootNavigator: true).pop();
    }
    catch(ex){
      Navigator.of(context, rootNavigator: true).pop();
      error(context, 'Usuario o contraseña incorrectos');
    }
  }
  setUsuario(dynamic data){
    _usuario.value=data;
    notifyListeners();
  }
  Future<void> registrar(BuildContext context,String nombre,String apellido1,String apellido2, String nick, String clave,String clave_repe,String email, String telefono,{bool actualizacion=false})async{
    String mensaje="";
    if (vacio(nombre) || vacio(apellido1) || vacio(apellido2) || vacio(nick) || !comprobar_clave(clave) || clave!=clave_repe || vacio(email) || !comprobar_telefono(telefono)){
      if (vacio(nombre)){
        mensaje+="Falta el nombre";
      }
      else if(vacio(apellido1)){
        mensaje+="Falta el 1º apellido";
      }
      else if(vacio(apellido2)){
        mensaje+="Falta el 2º apellido";
      }
      else if (vacio(nick)){
        mensaje+="Falta el nick";
      }
      else if (!comprobar_clave(clave)){
        mensaje+="La contraseña debe tener como mínimo 8 caracteres, una mayúscula, una minúscula, un nº y un símbolo";
      }
      else if (clave!=clave_repe){
        mensaje+="Las contraseñas no coinciden";
      }
      else if (vacio(email)){
        mensaje+="Falta el email";
      }
      else if (vacio(telefono)){
        mensaje+="Falta el teléfono";
      }
      else if (!comprobar_telefono(telefono)){
        mensaje+="Teléfono incorrecto";
      }
      error(context, mensaje);
    }
    else{
      Map<String,dynamic> usu={
        "id":actualizacion?_usuario.value['id']:Uuid().v4(),
        "nombre":nombre,
        "apellido1":apellido1,
        "apellido2":apellido2,
        "nick":nick,
        "clave":clave,
        "email":email,
        "telefono":telefono,
        "administrador":actualizacion?_usuario.value['administrador']:false,
        "operativo":true,
      };
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
      try{
        var accion=actualizacion?api.put:api.post;
        await accion(actualizacion?'Usuarios':'Register',options:new Options(headers: {"X-register-key":dotenv.env['REGISTER_KEY'],"Content-Type":"application/json"}),data:usu);
        if (!actualizacion){
          var res=await api.post('Login',data: {"user":usu['nick'],"clave":usu['clave']});
          await TokenService.saveToken(res.data['token']);
          await TokenService.saveRefreshToken(res.data['refreshToken']);
          _usuario.value=(await api.post('Usuario')).data;
          notifyListeners();
        }
        Navigator.of(context, rootNavigator: true).pop();
      }
      catch(ex){
        Navigator.of(context, rootNavigator: true).pop();
        error(context,'Campos repetidos');
      }
    }
  }
  Future<void> logout()async{
    await TokenService.clear();
    _usuario.value=null;
    notifyListeners();
  }
  double gasto_total(dynamic gasto){
    return double.parse('0'+gasto['km'].toString())+double.parse('0'+gasto['desplazamiento'].toString())+double.parse('0'+gasto['manutencion'].toString())+double.parse('0'+gasto['alojamiento'].toString());
  }
  bool contieneGastos(dynamic x){
    bool g=false;
    if (_gastos.value.where((y)=>minuscula(y['id_registro'])==minuscula(x['id'])).toList().isNotEmpty){
      dynamic gasto=_gastos.value.where((y)=>minuscula(y['id_registro'])==minuscula(x['id'])).toList()[0];
      g=gasto_total(gasto)>0;
    }
    return g;
  }
  Map<String,dynamic> getGasto(dynamic x){
    bool g=_gastos.value.where((y)=>minuscula(y['id_registro'])==minuscula(x['id'])).toList().isNotEmpty;
    return g?_gastos.value.where((y)=>minuscula(y['id_registro'])==minuscula(x['id'])).toList()[0]:{
      "id_registro":x['id'],
      "km":0.0,
      "desplazamiento":0.0,
      "manutencion":0.0,
      "alojamiento":0.0
    };
  }
  dynamic getCliente(String id){
    if (_clientes.value.where((x)=>minuscula(x['id'])==minuscula(id)).isEmpty){
      return null;
    }
    return _clientes.value.where((x)=>minuscula(x['id'])==minuscula(id)).toList()[0];
  }
  dynamic getClienteConProyecto(String id){
    if (getClientesConProyecto().where((x)=>minuscula(x['id'])==minuscula(id)).isEmpty){
      return null;
    }
    return _clientes.value.where((x)=>minuscula(x['id'])==minuscula(id)).toList()[0];
  }
  dynamic getCentro(String id){
    if (_centros.value.where((x)=>minuscula(x['id'])==minuscula(id)).isEmpty){
      return null;
    }
    return _centros.value.where((x)=>minuscula(x['id'])==minuscula(id)).toList()[0];
  }
  dynamic getCentroConProyecto(String id){
    if (getCentrosConProyecto().where((x)=>minuscula(x['id'])==minuscula(id)).isEmpty){
      return null;
    }
    return _centros.value.where((x)=>minuscula(x['id'])==minuscula(id)).toList()[0];
  }
  dynamic getClienteConCentro(String id){
    if (getClientesConCentro().where((x)=>minuscula(x['id'])==minuscula(id)).isEmpty){
      return null;
    }
    return _clientes.value.where((x)=>minuscula(x['id'])==minuscula(id)).toList()[0];
  }
  dynamic get usuario=>_usuario.value;
  List<dynamic> get usuarios=>_usuarios.value;
  List<dynamic> get clientes=>_clientes.value;
  List<dynamic> get centros=>_centros.value;
  List<dynamic> get proyectos=>_proyectos.value;
  List<dynamic> get registros=>_registros.value;
  List<dynamic> get gastos=>_gastos.value;
}