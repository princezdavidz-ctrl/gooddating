import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';

enum CovenantCallType { voice, video }
enum CovenantCallStatus { incoming, outgoing, missed, declined, completed }

@immutable
class CovenantCallRecord {
  const CovenantCallRecord({required this.id, required this.memberName, required this.type, required this.status, required this.date, this.duration});
  final String id;
  final String memberName;
  final CovenantCallType type;
  final CovenantCallStatus status;
  final DateTime date;
  final Duration? duration;
}

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key, this.records = const []});
  final List<CovenantCallRecord> records;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Calls')),
    body: records.isEmpty ? ListView(padding: const EdgeInsets.all(24), children: const [
      SizedBox(height: 28), Icon(Icons.call_outlined, size: 60, color: CovenantColors.gold),
      SizedBox(height: 18), Text('Your call history', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: CovenantColors.burgundyDark)),
      SizedBox(height: 10), Text('Voice and video calls will appear here after secure calling is connected.', textAlign: TextAlign.center, style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
      SizedBox(height: 28), _CallPrivacyNote(),
    ]) : ListView.separated(padding: const EdgeInsets.all(12), itemCount: records.length,
      separatorBuilder: (_,__) => const Divider(),
      itemBuilder: (context,index) {
        final r=records[index];
        final icon=r.type==CovenantCallType.video?Icons.videocam_outlined:Icons.call_outlined;
        return ListTile(leading: CircleAvatar(backgroundColor:CovenantColors.blush, child:Icon(icon,color:CovenantColors.burgundy)),
          title:Text(r.memberName), subtitle:Text('${r.status.name} • ${_callTime(r.date)}'),
          trailing: r.duration==null?null:Text('${r.duration!.inMinutes} min'));
      });
  }
}

class CallSetupScreen extends StatefulWidget {
  const CallSetupScreen({super.key});
  @override State<CallSetupScreen> createState()=>_CallSetupScreenState();
}
class _CallSetupScreenState extends State<CallSetupScreen>{
  bool _mic=false, _camera=false;
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Call settings')),
    body:ListView(padding:const EdgeInsets.all(20),children:[
      Text('Prepare for a safe call',style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:12),
      const Text('Covenant will request device permissions only when calling is implemented. These controls are previews, not actual permission requests.',style:TextStyle(color:CovenantColors.muted,fontFamily:'Arial',height:1.5)),
      const SizedBox(height:24),
      SwitchListTile(title:const Text('Microphone access'),subtitle:const Text('Permission request placeholder'),value:_mic,onChanged:(v)=>setState(()=>_mic=v)),
      SwitchListTile(title:const Text('Camera access'),subtitle:const Text('Permission request placeholder for video calls'),value:_camera,onChanged:(v)=>setState(()=>_camera=v)),
      const SizedBox(height:20),
      const _CallPrivacyNote(),
      const SizedBox(height:20),
      FilledButton(onPressed:()=>showDialog<void>(context:context,builder:(_)=>const AlertDialog(title:Text('Calling not yet available'),content:Text('Secure voice and video calling will be added after the calling service and permissions are implemented.'),))),child:const Text('Start a call')),
    ]),
  );
}

class _CallPrivacyNote extends StatelessWidget{
 const _CallPrivacyNote();
 @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:CovenantColors.blush,borderRadius:BorderRadius.circular(16)),child:const Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
  Icon(Icons.shield_outlined,color:CovenantColors.burgundy),SizedBox(width:12),Expanded(child:Text('Only call people you have matched with. Avoid sharing sensitive personal details. If you feel unsafe, end the call and use report or block tools.',style:TextStyle(color:CovenantColors.ink,fontFamily:'Arial',height:1.4))),
 ]));
}
String _callTime(DateTime d)=>'${d.day}/${d.month}/${d.year} • ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}';
