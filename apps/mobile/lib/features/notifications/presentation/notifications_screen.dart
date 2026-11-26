import 'package:flutter/material.dart';
import '../../../../app/app_theme.dart';

enum CovenantNotificationType { match, message, like, system }

class CovenantNotification {
  const CovenantNotification({required this.id, required this.title, required this.message, required this.type, required this.createdAt, this.read = false});
  final String id, title, message;
  final CovenantNotificationType type;
  final DateTime createdAt;
  final bool read;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.initialNotifications = const []});
  final List<CovenantNotification> initialNotifications;
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<CovenantNotification> _items;
  CovenantNotificationType? _filter;
  bool _matches = true, _messages = true, _likes = true, _system = true;
  @override
  void initState() { super.initState(); _items = List.of(widget.initialNotifications); }
  List<CovenantNotification> get _filtered => _items.where((n) => _filter == null || n.type == _filter).toList();
  IconData _icon(CovenantNotificationType t) => switch (t) {
    CovenantNotificationType.match => Icons.favorite,
    CovenantNotificationType.message => Icons.chat_bubble,
    CovenantNotificationType.like => Icons.favorite_border,
    CovenantNotificationType.system => Icons.notifications,
  };
  void _markRead(String id) => setState(() { _items = _items.map((n) => n.id == id ? CovenantNotification(id:n.id,title:n.title,message:n.message,type:n.type,createdAt:n.createdAt,read:true) : n).toList(); });
  void _markAll() => setState(() { _items = _items.map((n) => CovenantNotification(id:n.id,title:n.title,message:n.message,type:n.type,createdAt:n.createdAt,read:true)).toList(); });
  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => !n.read).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), actions: [
        IconButton(tooltip: 'Notification settings', icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _NotificationSettings(matches:_matches,messages:_messages,likes:_likes,system:_system,onChanged:(m,me,l,s)=>setState(()=>(_matches,_messages,_likes,_system)=(m,me,l,s)))))),
        if (unread > 0) TextButton(onPressed: _markAll, child: const Text('Read all')),
      ]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16,12,16,8), child: Wrap(spacing:8, children:[
          _FilterChip(label:'All',selected:_filter==null,onTap:()=>setState(()=>_filter=null)),
          _FilterChip(label:'Matches',selected:_filter==CovenantNotificationType.match,onTap:()=>setState(()=>_filter=CovenantNotificationType.match)),
          _FilterChip(label:'Messages',selected:_filter==CovenantNotificationType.message,onTap:()=>setState(()=>_filter=CovenantNotificationType.message)),
          _FilterChip(label:'Likes',selected:_filter==CovenantNotificationType.like,onTap:()=>setState(()=>_filter=CovenantNotificationType.like)),
          _FilterChip(label:'Updates',selected:_filter==CovenantNotificationType.system,onTap:()=>setState(()=>_filter=CovenantNotificationType.system)),
        ])),
        Expanded(child:_filtered.isEmpty ? Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
          Icon(Icons.notifications_none_rounded,size:56,color:CovenantColors.gold), const SizedBox(height:14),
          Text('You’re all caught up',style:Theme.of(context).textTheme.titleLarge), const SizedBox(height:8),
          const Text('New matches, messages and updates will appear here.',textAlign:TextAlign.center,style:TextStyle(color:CovenantColors.muted)),
        ]))) : ListView.separated(itemCount:_filtered.length,separatorBuilder:(_,__)=>const Divider(height:1),itemBuilder:(context,i){
          final n=_filtered[i]; return ListTile(
            leading:CircleAvatar(backgroundColor:n.read?CovenantColors.surface:CovenantColors.blush,child:Icon(_icon(n.type),color:CovenantColors.burgundy)),
            title:Text(n.title,style:TextStyle(fontWeight:n.read?FontWeight.normal:FontWeight.bold)),
            subtitle:Text(n.message), trailing:n.read?null:const Icon(Icons.circle,size:9,color:CovenantColors.gold),
            onTap:()=>_markRead(n.id),
          );
        })),
      ]),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label,required this.selected,required this.onTap});
  final String label; final bool selected; final VoidCallback onTap;
  @override Widget build(BuildContext context)=>ChoiceChip(label:Text(label),selected:selected,onSelected:(_)=>onTap(),selectedColor:CovenantColors.blush);
}

class _NotificationSettings extends StatefulWidget {
  const _NotificationSettings({required this.matches,required this.messages,required this.likes,required this.system,required this.onChanged});
  final bool matches,messages,likes,system; final void Function(bool,bool,bool,bool) onChanged;
  @override State<_NotificationSettings> createState()=>_NotificationSettingsState();
}
class _NotificationSettingsState extends State<_NotificationSettings>{
  late bool m,me,l,s;
  @override void initState(){super.initState();m=widget.matches;me=widget.messages;l=widget.likes;s=widget.system;}
  void update()=>widget.onChanged(m,me,l,s);
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Notification settings')),body:ListView(padding:const EdgeInsets.all(16),children:[
    SwitchListTile(title:const Text('Match notifications'),subtitle:const Text('When a mutual match is made'),value:m,onChanged:(v)=>setState(()=>m=v)..call()),
    SwitchListTile(title:const Text('Messages'),subtitle:const Text('New conversation messages'),value:me,onChanged:(v)=>setState(()=>me=v)..call()),
    SwitchListTile(title:const Text('Likes'),subtitle:const Text('Someone likes your profile'),value:l,onChanged:(v)=>setState(()=>l=v)..call()),
    SwitchListTile(title:const Text('App updates'),subtitle:const Text('Important service and account notices'),value:s,onChanged:(v)=>setState(()=>s=v)..call()),
    const SizedBox(height:12),const Text('These preferences are saved only for this prototype session. Push delivery and quiet hours are not configured yet.',style:TextStyle(color:CovenantColors.muted)),
  ]));
}
