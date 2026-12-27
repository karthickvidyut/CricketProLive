import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:video_player/video_player.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CricketProApp());
}

class CricketProApp extends StatelessWidget {
  const CricketProApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CricketPro Live',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0b7651), brightness: Brightness.dark), useMaterial3: true),
    home: const HomePage(),
  );
}

class LocalStore {
  static Database? _db;
  static Future<Database> get db async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(p.join(dir, 'cricketpro.db'), version: 2,
      onCreate: (d, v) async {
        await d.execute('CREATE TABLE teams(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)');
        await d.execute('CREATE TABLE players(id INTEGER PRIMARY KEY AUTOINCREMENT, teamId INTEGER NOT NULL, name TEXT NOT NULL)');
        await d.execute('CREATE TABLE matches(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, overs INTEGER, batting TEXT, bowling TEXT, runs INTEGER, wickets INTEGER, deliveryCount INTEGER, balls TEXT, created TEXT)');
      },
      onUpgrade: (d, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await d.execute('ALTER TABLE matches ADD COLUMN deliveryCount INTEGER DEFAULT 0');
        }
      });
    return _db!;
  }
  static Future<List<Map<String,Object?>>> teams() async => (await db).query('teams', orderBy:'id DESC');
  static Future<int> addTeam(String name) async => (await db).insert('teams', {'name':name});
  static Future<void> renameTeam(int id,String name) async => (await db).update('teams', {'name':name}, where:'id=?', whereArgs:[id]);
  static Future<void> deleteTeam(int id) async { final d=await db; await d.delete('players',where:'teamId=?',whereArgs:[id]); await d.delete('teams',where:'id=?',whereArgs:[id]); }
  static Future<List<Map<String,Object?>>> players(int team) async => (await db).query('players',where:'teamId=?',whereArgs:[team],orderBy:'id');
  static Future<void> addPlayer(int team,String name) async => (await db).insert('players', {'teamId':team,'name':name});
  static Future<void> editPlayer(int id,String name) async => (await db).update('players',{'name':name},where:'id=?',whereArgs:[id]);
  static Future<void> deletePlayer(int id) async => (await db).delete('players',where:'id=?',whereArgs:[id]);
  static Future<int> saveMatch(Map<String,Object?> data) async => (await db).insert('matches',data,conflictAlgorithm:ConflictAlgorithm.replace);
  static Future<List<Map<String,Object?>>> matches() async => (await db).query('matches',orderBy:'id DESC');
}

class Delivery {
  final String label, kind;
  final int bat, extra, legal, wicket;
  Delivery(this.label,this.kind,this.bat,this.extra,this.legal,this.wicket);
  Map<String,dynamic> toJson()=>{'label':label,'kind':kind,'bat':bat,'extra':extra,'legal':legal,'wicket':wicket};
  factory Delivery.fromJson(Map<String,dynamic> j)=>Delivery(j['label'],j['kind'],j['bat'],j['extra'],j['legal'],j['wicket']);
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  int tab=0;
  @override Widget build(BuildContext context)=>Scaffold(
    appBar: AppBar(title: const Text('🏏 CricketPro Live'), actions:[IconButton(icon:const Icon(Icons.info_outline),onPressed:()=>showAboutDialog(context:context,applicationName:'CricketPro Live',children:[const Text('Offline cricket scorer with local video replay.')]))]),
    body: IndexedStack(index:tab,children:const [TeamsPage(),MatchPage(),HistoryPage()]),
    bottomNavigationBar: NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
      NavigationDestination(icon:Icon(Icons.groups),label:'Teams'),
      NavigationDestination(icon:Icon(Icons.sports_cricket),label:'Scoring'),
      NavigationDestination(icon:Icon(Icons.history),label:'History')]),
  );
}

Future<String?> askText(BuildContext c,String title,[String initial='']) async {
  final ctl=TextEditingController(text:initial);
  return showDialog<String>(context:c,builder:(ctx)=>AlertDialog(title:Text(title),content:TextField(controller:ctl,autofocus:true,decoration:const InputDecoration(hintText:'Enter name')),actions:[
    TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
    FilledButton(onPressed:()=>Navigator.pop(ctx,ctl.text.trim()),child:const Text('Save'))]));
}
class TeamsPage extends StatefulWidget { const TeamsPage({super.key}); @override State<TeamsPage> createState()=>_TeamsPageState(); }
class _TeamsPageState extends State<TeamsPage> {
  List<Map<String,Object?>> teams=[];
  @override void initState(){super.initState();load();}
  Future<void> load() async {teams=await LocalStore.teams();if(mounted)setState((){});}
  Future<void> create() async {final n=await askText(context,'New team');if(n!=null&&n.isNotEmpty){await LocalStore.addTeam(n);await load();}}
  Future<void> players(Map<String,Object?> team) async {await Navigator.push(context,MaterialPageRoute(builder:(_)=>PlayersPage(teamId:team['id'] as int,teamName:team['name'] as String)));await load();}
  @override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('Your teams',style:Theme.of(c).textTheme.headlineSmall),FilledButton.icon(onPressed:create,icon:const Icon(Icons.add),label:const Text('Add team'))]),
    const SizedBox(height:12),Expanded(child:teams.isEmpty?const Center(child:Text('Create a team to add players.')):ListView(children:teams.map((t)=>Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.shield)),title:Text(t['name'] as String),subtitle:const Text('Tap to manage players'),onTap:()=>players(t),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='rename'){final n=await askText(c,'Rename team',t['name'] as String);if(n!=null&&n.isNotEmpty)await LocalStore.renameTeam(t['id'] as int,n);}else{await LocalStore.deleteTeam(t['id'] as int);}await load();},itemBuilder:(_)=>const [PopupMenuItem(value:'rename',child:Text('Rename')),PopupMenuItem(value:'delete',child:Text('Delete'))])))).toList()))
  ]));
}
class PlayersPage extends StatefulWidget {final int teamId;final String teamName;const PlayersPage({super.key,required this.teamId,required this.teamName});@override State<PlayersPage> createState()=>_PlayersPageState();}
class _PlayersPageState extends State<PlayersPage>{
 List<Map<String,Object?>> players=[];
 @override void initState(){super.initState();load();}
 Future<void> load()async{players=await LocalStore.players(widget.teamId);if(mounted)setState((){});}
 Future<void> add()async{final n=await askText(context,'Add player');if(n!=null&&n.isNotEmpty){await LocalStore.addPlayer(widget.teamId,n);await load();}}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(widget.teamName)),floatingActionButton:FloatingActionButton.extended(onPressed:add,icon:const Icon(Icons.person_add),label:const Text('Add player')),body:ListView(children:players.map((x)=>ListTile(leading:const Icon(Icons.person),title:Text(x['name'] as String),trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='edit'){final n=await askText(c,'Edit player',x['name'] as String);if(n!=null&&n.isNotEmpty)await LocalStore.editPlayer(x['id'] as int,n);}else{await LocalStore.deletePlayer(x['id'] as int);}await load();},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))]))).toList()));
}

class MatchPage extends StatefulWidget{const MatchPage({super.key});@override State<MatchPage> createState()=>_MatchPageState();}
class _MatchPageState extends State<MatchPage>{
 final batCtl=TextEditingController(text:'Home XI'), bowlCtl=TextEditingController(text:'Away XI');
 int overs=20,runs=0,wickets=0,legal=0; List<Delivery> balls=[]; String striker='Batter 1',non='Batter 2',bowler='Bowler 1'; String? videoPath;
 int get extras=>balls.fold(0,(a,b)=>a+b.extra);
 String get overText=>'${legal~/6}.${legal%6}';
 void add(String label,String kind,int bat,int extra,int isLegal,int wicket){setState((){balls.add(Delivery(label,kind,bat,extra,isLegal,wicket));runs+=bat+extra;wickets+=wicket;legal+=isLegal;if(isLegal==1&&legal%6==0){final t=striker;striker=non;non=t;}});}
 Future<void> noBallDialog() async {
  int batRuns=0, additional=0;
  final result=await showDialog<Map<String,int>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
    title:const Text('No-ball scoring'),
    content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Runs completed off the bat'),
      Wrap(spacing:6,children:[0,1,2,3,4,6].map((v)=>ChoiceChip(label:Text('$v'),selected:batRuns==v,onSelected:(_)=>refresh(()=>batRuns=v))).toList()),
      const SizedBox(height:12),
      const Text('Additional no-ball extras (beyond the 1-run penalty)'),
      Wrap(spacing:6,children:[0,1,2,3,4,5].map((v)=>ChoiceChip(label:Text('$v'),selected:additional==v,onSelected:(_)=>refresh(()=>additional=v))).toList()),
      const SizedBox(height:8),
      Text('Total added to score: ${1+batRuns+additional}'),
      const Text('No-ball adds zero runs and does not count among the six legal balls under this custom match rule.',style:TextStyle(fontSize:12)),
    ]),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,{'bat':batRuns,'extra':1+additional}),child:const Text('Add delivery'))],
  )));
  if(result!=null)add('Nb${result['bat']!>0?' + ${result['bat']} bat':''}','no-ball',result['bat']!,result['extra']!,1,0);
 }
 Future<void> editDelivery(int index) async {
  if(index<0||index>=balls.length)return;
  final old=balls[index];
  int bat=old.bat,extra=old.extra,wicket=old.wicket,legal=old.legal;
  String kind=old.kind;
  final result=await showDialog<Map<String,dynamic>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
    title:Text('Edit delivery ${index+1}'),
    content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      DropdownButtonFormField<String>(initialValue:kind,decoration:const InputDecoration(labelText:'Delivery type'),items:['run','wide','no-ball','bye','leg-bye','penalty','wicket'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>refresh(()=>kind=v??kind)),
      const SizedBox(height:8),const Text('Bat runs'),
      Wrap(spacing:5,children:[0,1,2,3,4,6].map((v)=>ChoiceChip(label:Text('$v'),selected:bat==v,onSelected:(_)=>refresh(()=>bat=v))).toList()),
      const SizedBox(height:8),TextFormField(initialValue:'$extra',keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Total extras'),onChanged:(v)=>extra=int.tryParse(v)??extra),
      SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Legal delivery'),value:legal==1,onChanged:(v)=>refresh(()=>legal=v?1:0)),
      SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Wicket'),value:wicket==1,onChanged:(v)=>refresh(()=>wicket=v?1:0)),
      Text('Total runs on this ball: ${bat+extra}',style:const TextStyle(fontWeight:FontWeight.bold)),
    ])),
    actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,{'bat':bat,'extra':extra,'wicket':wicket,'legal':legal,'kind':kind}),child:const Text('Save changes'))],
  )));
  if(result==null)return;
  setState((){
    runs-=old.bat+old.extra;wickets-=old.wicket;legal-=old.legal;
    final replacement=Delivery('${result['kind']}',result['kind'],result['bat'],result['extra'],result['legal'],result['wicket']);
    balls[index]=replacement;
    runs+=replacement.bat+replacement.extra;wickets+=replacement.wicket;legal+=replacement.legal;
  });
 }
 void undo(){if(balls.isEmpty)return;setState((){final b=balls.removeLast();runs-=b.bat+b.extra;wickets-=b.wicket;legal-=b.legal;});}
 Future<void> save()async{await LocalStore.saveMatch({'title':'${batCtl.text} vs ${bowlCtl.text}','overs':overs,'batting':batCtl.text,'bowling':bowlCtl.text,'runs':runs,'wickets':wickets,'deliveryCount':legal,'balls':jsonEncode(balls.map((e)=>e.toJson()).toList()),'created':DateTime.now().toIso8601String()});if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Match saved on this device')));}
 Future<void> record()async{try{final cams=await availableCameras();if(!mounted)return;if(cams.isEmpty)throw Exception('No camera found');final path=await Navigator.push<String>(context,MaterialPageRoute(builder:(_)=>RecordPage(camera:cams.first)));if(!mounted)return;if(path!=null)setState(()=>videoPath=path);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Camera unavailable: $e')));}}
 void replay() {if(videoPath==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Record a replay clip first.')));return;}Navigator.push(context,MaterialPageRoute(builder:(_)=>VideoPage(path:videoPath!)));}
 Widget scoreButton(String t,VoidCallback f)=>FilledButton(onPressed:f,style:FilledButton.styleFrom(padding:const EdgeInsets.symmetric(vertical:16)),child:Text(t,style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)));
 @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(14),children:[
  Text('Match setup',style:Theme.of(c).textTheme.titleLarge),
  Row(children:[Expanded(child:TextField(controller:batCtl,decoration:const InputDecoration(labelText:'Batting team'))),const SizedBox(width:8),Expanded(child:TextField(controller:bowlCtl,decoration:const InputDecoration(labelText:'Bowling team')))]),
  Row(children:[const Text('Overs'),const SizedBox(width:12),DropdownButton<int>(value:overs,items:[5,10,15,20,50].map((v)=>DropdownMenuItem(value:v,child:Text('$v'))).toList(),onChanged:(v)=>setState(()=>overs=v ?? overs)),const Spacer(),Text('Over $overText / $overs',style:const TextStyle(fontWeight:FontWeight.bold))]),
  Card(color:Theme.of(c).colorScheme.primaryContainer,child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[Text('$runs / $wickets',style:Theme.of(c).textTheme.displayMedium?.copyWith(color:Theme.of(c).colorScheme.onPrimaryContainer,fontWeight:FontWeight.bold)),Text('$overText overs   •   Extras $extras',style:TextStyle(color:Theme.of(c).colorScheme.onPrimaryContainer)),const SizedBox(height:8),Text('$striker*  •  $non',style:TextStyle(color:Theme.of(c).colorScheme.onPrimaryContainer)),Text('Bowler: $bowler',style:TextStyle(color:Theme.of(c).colorScheme.onPrimaryContainer))]))),
  const SizedBox(height:8),Text('Runs',style:Theme.of(c).textTheme.titleMedium),
  GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:3,childAspectRatio:2.1,children:[0,1,2,3,4,6].map((v)=>Padding(padding:const EdgeInsets.all(4),child:scoreButton('$v run${v==1?'':'s'}',()=>add('$v','run',v,0,1,0)))).toList()),
  Text('Extras & wicket',style:Theme.of(c).textTheme.titleMedium),
  const Text('Umpire marks every delivery. Only normal deliveries count toward the six legal balls; wide adds 1 run and no-ball adds 0 runs without counting as a legal ball.',style:TextStyle(fontSize:12)),
  GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:2.2,children:[
   Padding(padding:const EdgeInsets.all(4),child:scoreButton('Wide +1',()=>add('Wd','wide',0,1,0,0))),
   Padding(padding:const EdgeInsets.all(4),child:scoreButton('No ball (0 runs)',()=>add('Nb','no-ball',0,0,0,0))),
   Padding(padding:const EdgeInsets.all(4),child:scoreButton('Bye +1',()=>add('B','bye',0,1,1,0))),
   Padding(padding:const EdgeInsets.all(4),child:scoreButton('Leg bye +1',()=>add('Lb','leg-bye',0,1,1,0))),
   Padding(padding:const EdgeInsets.all(4),child:scoreButton('WICKET',()=>add('W','wicket',0,0,1,1))),
   Padding(padding:const EdgeInsets.all(4),child:scoreButton('Penalty +5',()=>add('P','penalty',0,5,0,0))),
  ]),
  Row(children:[Expanded(child:OutlinedButton.icon(onPressed:undo,icon:const Icon(Icons.undo),label:const Text('Undo ball'))),const SizedBox(width:8),Expanded(child:FilledButton.icon(onPressed:save,icon:const Icon(Icons.save),label:const Text('Save match')))]),
  const SizedBox(height:8),Text('Replay / camera',style:Theme.of(c).textTheme.titleMedium),
  Row(children:[Expanded(child:OutlinedButton.icon(onPressed:record,icon:const Icon(Icons.videocam),label:const Text('Record clip'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:replay,icon:const Icon(Icons.play_circle),label:const Text('Play replay')))]),
  if(videoPath!=null)Text('Saved clip: ${p.basename(videoPath!)}',style:Theme.of(c).textTheme.bodySmall),
  const SizedBox(height:8),Text('Umpire ball tracking • tap edit to correct any delivery',style:Theme.of(c).textTheme.titleMedium),
  ...balls.asMap().entries.toList().reversed.take(18).map((entry)=>ListTile(dense:true,leading:CircleAvatar(child:Text('${entry.key+1}')),title:Text('${entry.value.label} • ${entry.value.kind}'),subtitle:Text('Bat ${entry.value.bat}, extras ${entry.value.extra} • legal ball: ${entry.value.legal==1?'yes':'no'} • wicket ${entry.value.wicket==1?'yes':'no'}'),trailing:IconButton(tooltip:'Umpire: edit this delivery',icon:const Icon(Icons.edit),onPressed:()=>editDelivery(entry.key)))), 

 ]);
}
class RecordPage extends StatefulWidget{final CameraDescription camera;const RecordPage({super.key,required this.camera});@override State<RecordPage> createState()=>_RecordPageState();}
class _RecordPageState extends State<RecordPage>{
 CameraController? ctl;bool recording=false;String? error;
 @override void initState(){super.initState();init();}
 Future<void> init()async{try{ctl=CameraController(widget.camera,ResolutionPreset.high,enableAudio:true);await ctl!.initialize();if(mounted)setState((){});}catch(e){error=e.toString();if(mounted)setState((){});}}
 Future<void> toggle()async{if(ctl==null)return;if(!recording){await ctl!.prepareForVideoRecording();await ctl!.startVideoRecording();setState(()=>recording=true);}else{final x=await ctl!.stopVideoRecording();final dir=await getApplicationDocumentsDirectory();final target=p.join(dir.path,'replay_${DateTime.now().millisecondsSinceEpoch}.mp4');await File(x.path).copy(target);if(mounted)Navigator.pop(context,target);}}
 @override void dispose(){ctl?.dispose();super.dispose();}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Record replay')),body:error!=null?Center(child:Text(error!)):ctl==null||!ctl!.value.isInitialized?const Center(child:CircularProgressIndicator()):Column(children:[Expanded(child:CameraPreview(ctl!)),Padding(padding:const EdgeInsets.all(20),child:FilledButton.icon(onPressed:toggle,icon:Icon(recording?Icons.stop:Icons.fiber_manual_record),label:Text(recording?'Stop and save':'Start recording')))]));
}
class VideoPage extends StatefulWidget{final String path;const VideoPage({super.key,required this.path});@override State<VideoPage> createState()=>_VideoPageState();}
class _VideoPageState extends State<VideoPage>{VideoPlayerController? ctl;@override void initState(){super.initState();ctl=VideoPlayerController.file(File(widget.path))..initialize().then((_){if(mounted)setState((){});});}
@override void dispose(){ctl?.dispose();super.dispose();}
@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Video replay')),body:ctl==null||!ctl!.value.isInitialized?const Center(child:CircularProgressIndicator()):Column(children:[AspectRatio(aspectRatio:ctl!.value.aspectRatio,child:VideoPlayer(ctl!)),VideoProgressIndicator(ctl!,allowScrubbing:true,padding:const EdgeInsets.all(16)),IconButton(icon:Icon(ctl!.value.isPlaying?Icons.pause:Icons.play_arrow),onPressed:(){setState(()=>ctl!.value.isPlaying?ctl!.pause():ctl!.play());})]));}
class HistoryPage extends StatefulWidget{const HistoryPage({super.key});@override State<HistoryPage> createState()=>_HistoryPageState();}
class _HistoryPageState extends State<HistoryPage>{List<Map<String,Object?>> rows=[];@override void initState(){super.initState();load();}Future<void> load()async{rows=await LocalStore.matches();if(mounted)setState((){});}
@override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(12),children:[Text('Saved matches',style:Theme.of(c).textTheme.headlineSmall),const SizedBox(height:8),if(rows.isEmpty)const Text('No saved matches yet.') ,...rows.map((m)=>Card(child:ListTile(leading:const Icon(Icons.sports_cricket),title:Text(m['title'] as String),subtitle:Text('${m['runs']}/${m['wickets']} • ${m['deliveryCount']} deliveries • ${m['created']}'))))]);}
