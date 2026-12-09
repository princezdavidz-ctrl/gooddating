import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';

class SafetyCentreScreen extends StatelessWidget {
 const SafetyCentreScreen({super.key});
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Safety centre')),
  body:ListView(padding:const EdgeInsets.all(20),children:[
    Text('Your safety comes first',style:Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height:8),
    const Text('Covenant is designed for intentional relationships. Use these practices to protect yourself online and when meeting.',style:TextStyle(color:CovenantColors.muted,fontFamily:'Arial',height:1.5)),
    const SizedBox(height:20),
    _SafetyCard(icon:Icons.verified_user_outlined,title:'Protect your information',body:'Keep financial details, passwords, identity documents and private addresses confidential. Do not send money to people you meet here.'),
    _SafetyCard(icon:Icons.video_call_outlined,title:'Before meeting or calling',body:'Consider a video call first. Choose a public place for an initial meeting, arrange your own transport and tell a trusted person your plans.'),
    _SafetyCard(icon:Icons.flag_outlined,title:'Report concerning behavior',body:'Report harassment, threats, scams, impersonation or inappropriate behavior. Reports are submitted securely and recorded for moderation. A dedicated review and appeal workflow is still being built.'),
    _SafetyCard(icon:Icons.block_outlined,title:'Block',body:'Blocking prevents further contact and removes the member from discovery and active conversations.'),
    _SafetyCard(icon:Icons.lock_outline,title:'Privacy and consent',body:'Share only what you are comfortable sharing. Do not pressure another member to reveal personal information or meet.'),
    _SafetyCard(icon:Icons.emergency_outlined,title:'If you are in immediate danger',body:'Leave the situation if possible and contact local emergency services or someone you trust. Covenant is not an emergency-response service.'),
  ]));
}
class _SafetyCard extends StatelessWidget{
 const _SafetyCard({required this.icon,required this.title,required this.body});
 final IconData icon;final String title;final String body;
 @override Widget build(BuildContext context)=>Card(color:CovenantColors.surface,elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:const BorderSide(color:CovenantColors.border)),margin:const EdgeInsets.only(bottom:12),child:Padding(padding:const EdgeInsets.all(16),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:CovenantColors.burgundy,size:24),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.bold,color:CovenantColors.burgundyDark)),const SizedBox(height:6),Text(body,style:const TextStyle(fontFamily:'Arial',height:1.45,color:CovenantColors.ink))]))])));
}
