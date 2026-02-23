import 'package:grp/variables.dart';
import 'package:flutter/material.dart';

class SingleItem extends StatefulWidget {
  final String title;
  final Function() onTap;
  final bool selected;
  final bool finished;
  const SingleItem(this.onTap,this.title,{super.key,this.selected=false,this.finished=true});
  @override
  State<SingleItem> createState() => SingleItemState();
}

class SingleItemState extends State<SingleItem> with TickerProviderStateMixin{
  BorderRadius br=BorderRadius.circular(10);
  late AnimationController moveController;
  late Animation<double> move;
  bool moviendo=false;
  Future<void> mover()async{
    setState((){
      moviendo=true;
    });
    await moveController.forward();
  }
  @override
  void initState(){
    super.initState();
    moveController=AnimationController(vsync: this,duration: Duration(milliseconds: 250));
    move=Tween<double>(begin: 0,end: 1).animate(moveController);
  }
  @override
  void dispose(){
    super.dispose();
    moveController.dispose();
  }
  @override
  Widget build(BuildContext context) {
    bool selected=widget.selected && !moviendo;
    return AnimatedBuilder(animation: move,builder: (context,child){
      return Transform.translate(offset: Offset(move.value * 500, 0),child: child,);
    },
    child:InkWell(borderRadius: br,onTap: (){widget.onTap();},child: Container(decoration: BoxDecoration(borderRadius: br,border: BoxBorder.all(width: 1,color: widget.finished?white38:cyanAccent),backgroundBlendMode: BlendMode.lighten,color: selected?gold:widget.finished?dark:black),
    padding: EdgeInsets.all(10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,mainAxisSize: MainAxisSize.min,children: [
      Text(widget.title,style: TextStyle(fontSize: 25,color: selected?black:widget.finished?gold:cyanAccent,fontWeight: FontWeight.bold),),
    ],),
  ),));
  }
}