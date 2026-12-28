import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';


Widget _defaultPlayerDp({double radius = 20}) {
  return CircleAvatar(
    radius: radius,
    backgroundColor: const Color(0xff123a5c),
    child: Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff1b5b87), Color(0xff0b2038)],
        ),
        border: Border.all(color: const Color(0xff45cfff), width: 1.3),
      ),
      child: Icon(
        Icons.sports_cricket_rounded,
        color: const Color(0xff8ce8ff),
        size: radius * 1.05,
      ),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CricketProApp());
}

class CricketProApp extends StatelessWidget {
  const CricketProApp({super.key});

  static const Color _background = Color(0xff050f1e);
  static const Color _surface = Color(0xff10223a);
  static const Color _surfaceRaised = Color(0xff19314d);
  static const Color _mint = Color(0xff59d7ff);
  static const Color _emerald = Color(0xff0879d8);

  @override
  Widget build(BuildContext context) {
    final baseText = ThemeData.dark().textTheme.apply(
      bodyColor: const Color(0xffe8f1f5),
      displayColor: Colors.white,
    );

    final cricketTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff258fe8),
        brightness: Brightness.dark,
        surface: _surface,
      ).copyWith(
        primary: _mint,
        onPrimary: const Color(0xff04251d),
        secondary: const Color(0xff4b9df5),
        onSecondary: Colors.white,
        error: const Color(0xffff6878),
        onError: Colors.white,
        surface: _surface,
        onSurface: const Color(0xffedf5f7),
        surfaceContainerHighest: _surfaceRaised,
        onSurfaceVariant: const Color(0xffa8bdca),
        outline: const Color(0xff355064),
        outlineVariant: const Color(0xff243c50),
        tertiary: const Color(0xffb477ff),
        onTertiary: const Color(0xff2c1b00),
      ),
      scaffoldBackgroundColor: _background,
      textTheme: baseText.copyWith(
        displayLarge: baseText.displayLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1.5),
        displayMedium: baseText.displayMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1.1),
        headlineLarge: baseText.headlineLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -.5),
        headlineMedium: baseText.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.3),
        titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.2),
        titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        bodyLarge: baseText.bodyLarge?.copyWith(height: 1.35),
        bodyMedium: baseText.bodyMedium?.copyWith(height: 1.35),
        labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: .2),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _background,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 18,
        toolbarHeight: 68,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4),
        iconTheme: IconThemeData(color: Color(0xffd9e9ef), size: 23),
      ),
      cardTheme: CardThemeData(
        color: _surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xff1d394e), width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xff071426),
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xff193b5b),
        elevation: 0,
        height: 76,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          fontSize: 10,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w900 : FontWeight.w600,
          color: states.contains(WidgetState.selected) ? _mint : const Color(0xff91a6b4),
          letterSpacing: .15,
        )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
          size: 23,
          color: states.contains(WidgetState.selected) ? _mint : const Color(0xff9bb0bd),
        )),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xff142942),
        hintStyle: const TextStyle(color: Color(0xff8299a8)),
        labelStyle: const TextStyle(color: Color(0xffa9c0cc), fontWeight: FontWeight.w600),
        floatingLabelStyle: const TextStyle(color: _mint, fontWeight: FontWeight.w800),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xff29465b))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xff29465b))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _mint, width: 1.6)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xffff6878))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xffff6878), width: 1.5)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _emerald,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xff29443e),
          disabledForegroundColor: const Color(0xff8aa79c),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _mint,
          side: const BorderSide(color: Color(0xff3976a8)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: _mint, textStyle: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xff294154), thickness: 1, space: 20),
      listTileTheme: const ListTileThemeData(
        iconColor: _mint,
        textColor: Color(0xffeaf3f6),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xff183448),
        selectedColor: const Color(0xff15533f),
        side: const BorderSide(color: Color(0xff31566a)),
        labelStyle: const TextStyle(color: Color(0xffeaf4f6), fontWeight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xff102438),
        surfaceTintColor: Colors.transparent,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
        contentTextStyle: const TextStyle(color: Color(0xffd2e0e7), height: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25), side: const BorderSide(color: Color(0xff29465b))),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xff102438),
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Color(0xff102438),
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xff17384a),
        contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: _mint, linearTrackColor: Color(0xff244154)),
    );

    return MaterialApp(
      title: 'CricketPro Live',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: cricketTheme,
      theme: cricketTheme,
      home: const HomePage(),
    );
  }
}

class LocalStore {
  static Database? _db;
  static Future<Database> get db async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(p.join(dir, 'cricketpro.db'), version: 5,
      onCreate: (d, v) async {
        await d.execute('CREATE TABLE teams(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)');
        await d.execute('CREATE TABLE players(id INTEGER PRIMARY KEY AUTOINCREMENT, teamId INTEGER NOT NULL, name TEXT NOT NULL)');
        await d.execute('CREATE TABLE matches(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, overs INTEGER, batting TEXT, bowling TEXT, runs INTEGER, wickets INTEGER, deliveryCount INTEGER, balls TEXT, created TEXT, battingPlayers TEXT, bowlingPlayers TEXT)');
        await d.execute('CREATE TABLE profiles(id INTEGER PRIMARY KEY AUTOINCREMENT, firstName TEXT NOT NULL, lastName TEXT NOT NULL, email TEXT NOT NULL UNIQUE, phone TEXT, photoPath TEXT, preferredGround TEXT, created TEXT)');
        await d.execute('CREATE TABLE events(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, ground TEXT NOT NULL, eventDate TEXT NOT NULL, eventTime TEXT NOT NULL, team1Name TEXT NOT NULL DEFAULT \'Team 1\', team2Name TEXT NOT NULL DEFAULT \'Team 2\', created TEXT NOT NULL)');
        await d.execute('CREATE TABLE event_votes(id INTEGER PRIMARY KEY AUTOINCREMENT, eventId INTEGER NOT NULL, profileId INTEGER NOT NULL, vote TEXT NOT NULL, updated TEXT NOT NULL, UNIQUE(eventId,profileId))');
        await d.execute('CREATE TABLE event_team_members(id INTEGER PRIMARY KEY AUTOINCREMENT, eventId INTEGER NOT NULL, profileId INTEGER NOT NULL, teamNo INTEGER NOT NULL, UNIQUE(eventId,profileId))');
      },
      onUpgrade: (d, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await d.execute('ALTER TABLE matches ADD COLUMN deliveryCount INTEGER DEFAULT 0');
        }
        if (oldVersion < 3) {
          await d.execute('CREATE TABLE profiles(id INTEGER PRIMARY KEY AUTOINCREMENT, firstName TEXT NOT NULL, lastName TEXT NOT NULL, email TEXT NOT NULL UNIQUE, phone TEXT, photoPath TEXT, preferredGround TEXT, created TEXT)');
        }
        if (oldVersion < 4) {
          await d.execute('CREATE TABLE events(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, ground TEXT NOT NULL, eventDate TEXT NOT NULL, eventTime TEXT NOT NULL, team1Name TEXT NOT NULL DEFAULT \'Team 1\', team2Name TEXT NOT NULL DEFAULT \'Team 2\', created TEXT NOT NULL)');
          await d.execute('CREATE TABLE event_votes(id INTEGER PRIMARY KEY AUTOINCREMENT, eventId INTEGER NOT NULL, profileId INTEGER NOT NULL, vote TEXT NOT NULL, updated TEXT NOT NULL, UNIQUE(eventId,profileId))');
          await d.execute('CREATE TABLE event_team_members(id INTEGER PRIMARY KEY AUTOINCREMENT, eventId INTEGER NOT NULL, profileId INTEGER NOT NULL, teamNo INTEGER NOT NULL, UNIQUE(eventId,profileId))');
        }
        if (oldVersion < 5) {
          await d.execute('ALTER TABLE matches ADD COLUMN battingPlayers TEXT');
          await d.execute('ALTER TABLE matches ADD COLUMN bowlingPlayers TEXT');
        }
      });
    return _db!;
  }
  static Future<List<Map<String,Object?>>> profiles() async => (await db).query('profiles',orderBy:'id DESC');
  static Future<int> addProfile(Map<String,Object?> data) async => (await db).insert('profiles',data,conflictAlgorithm:ConflictAlgorithm.abort);
  static Future<void> updateProfile(int id, Map<String,Object?> data) async => (await db).update('profiles',data,where:'id=?',whereArgs:[id]);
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
  static Future<List<Map<String,Object?>>> events() async => (await db).query('events',orderBy:'eventDate DESC,eventTime DESC');
  static Future<int> addEvent(Map<String,Object?> data) async => (await db).insert('events',data);
  static Future<void> updateEvent(int id, Map<String,Object?> data) async => (await db).update('events',data,where:'id=?',whereArgs:[id]);
  static Future<List<Map<String,Object?>>> votes(int eventId) async => (await db).rawQuery('SELECT v.profileId,v.vote,v.updated,p.firstName,p.lastName,p.email,p.photoPath FROM event_votes v JOIN profiles p ON p.id=v.profileId WHERE v.eventId=? ORDER BY p.firstName,p.lastName',[eventId]);
  static Future<void> setVote(int eventId,int profileId,String vote) async => (await db).insert('event_votes',{'eventId':eventId,'profileId':profileId,'vote':vote,'updated':DateTime.now().toIso8601String()},conflictAlgorithm:ConflictAlgorithm.replace);
  static Future<List<Map<String,Object?>>> teamMembers(int eventId) async => (await db).rawQuery('SELECT m.profileId,m.teamNo,p.firstName,p.lastName,p.photoPath FROM event_team_members m JOIN profiles p ON p.id=m.profileId WHERE m.eventId=? ORDER BY p.firstName,p.lastName',[eventId]);
  static Future<void> assignEventPlayer(int eventId,int profileId,int teamNo) async => (await db).insert('event_team_members',{'eventId':eventId,'profileId':profileId,'teamNo':teamNo},conflictAlgorithm:ConflictAlgorithm.replace);
  static Future<void> removeEventPlayer(int eventId,int profileId) async { final d=await db; await d.delete('event_team_members',where:'eventId=? AND profileId=?',whereArgs:[eventId,profileId]); }
  static Future<void> clearEventTeams(int eventId) async => (await db).delete('event_team_members',where:'eventId=?',whereArgs:[eventId]);
}

class Delivery {
  final String label, kind;
  final int bat, extra, legal, wicket;
  final String? wicketType, dismissedBatter, incomingBatter, bowlerName, batterName;
  Delivery(this.label,this.kind,this.bat,this.extra,this.legal,this.wicket,
      {this.wicketType,this.dismissedBatter,this.incomingBatter,this.bowlerName,this.batterName});
  String get commentary {
    if(kind=='wide') return 'Wide delivery — 1 extra run. Re-bowl required.';
    if(kind=='no-ball') return 'No-ball — 0 runs added under your scoring rule. Re-bowl required.';
    if(kind=='wicket') return 'WICKET! The batter is dismissed.';
    if(kind=='bye') return '$extra bye ${extra==1?'run':'runs'} taken.';
    if(kind=='leg-bye') return '$extra leg-bye ${extra==1?'run':'runs'} added.';
    if(kind=='penalty') return '$extra penalty runs awarded.';
    if(bat==0) return 'Dot ball — safely defended.';
    if(bat==1) return 'Quick single taken.';
    if(bat==2) return 'Good running — two runs.';
    if(bat==3) return 'Excellent running — three runs.';
    if(bat==4) return 'FOUR! Beautiful boundary.';
    if(bat==6) return 'SIX! Hit over the boundary.';
    return '$bat runs scored.';
  }
  Map<String,dynamic> toJson()=>{'label':label,'kind':kind,'bat':bat,'extra':extra,'legal':legal,'wicket':wicket,'wicketType':wicketType,'dismissedBatter':dismissedBatter,'incomingBatter':incomingBatter,'bowlerName':bowlerName,'batterName':batterName};
  factory Delivery.fromJson(Map<String,dynamic> j)=>Delivery(j['label'],j['kind'],j['bat'],j['extra'],j['legal'],j['wicket'],wicketType:j['wicketType'],dismissedBatter:j['dismissedBatter'],incomingBatter:j['incomingBatter'],bowlerName:j['bowlerName'],batterName:j['batterName']);
}

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState()=>_HomePageState(); }
class _HomePageState extends State<HomePage> {
  int tab=0;
  void _setScoringOrientation(bool scoring) {
    SystemChrome.setPreferredOrientations(scoring
      ? const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
      : const [DeviceOrientation.portraitUp]);
  }
  @override void dispose(){_setScoringOrientation(false);super.dispose();}
  @override
  Widget build(BuildContext context) {
    final landscapeScoring = tab == 4 && MediaQuery.of(context).orientation == Orientation.landscape;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: landscapeScoring ? 48 : 56,
        title: Text('🏏 CricketPro Live', style: TextStyle(fontSize: landscapeScoring ? 18 : 20)),
        actions: [
          if (tab == 4)
            IconButton(
              tooltip: 'Rotate scoring screen',
              icon: const Icon(Icons.screen_rotation_alt),
              onPressed: () {
                final landscape = MediaQuery.of(context).orientation == Orientation.landscape;
                SystemChrome.setPreferredOrientations(landscape
                    ? const [DeviceOrientation.portraitUp]
                    : const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
              },
            ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'CricketPro Live',
              children: const [Text('Offline cricket scorer with local video replay.')],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: tab,
          children: [
            DashboardPage(onNavigate: (v) { _setScoringOrientation(v == 4); setState(() => tab = v); }),
            const TeamsPage(),
            const RegistrationPage(),
            const EventsPage(),
            const MatchPage(),
            const AiCricketPage(),
            const HistoryPage(),
          ],
        ),
      ),
      // The seven-tab navigation consumes too much height in landscape and
      // was covering the umpire console. Keep it on portrait screens only.
      bottomNavigationBar: landscapeScoring ? null : NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) { _setScoringOrientation(v == 4); setState(() => tab = v); },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups), label: 'Teams'),
          NavigationDestination(icon: Icon(Icons.person_add_alt_1_outlined), selectedIcon: Icon(Icons.person), label: 'Players'),
          NavigationDestination(icon: Icon(Icons.event_available_outlined), selectedIcon: Icon(Icons.event), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.sports_cricket_outlined), selectedIcon: Icon(Icons.sports_cricket), label: 'Scoring'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'AI Coach'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}


class DashboardPage extends StatefulWidget {
 final ValueChanged<int> onNavigate;
 const DashboardPage({super.key,required this.onNavigate});
 @override State<DashboardPage> createState()=>_DashboardPageState();
}
class _DashboardPageState extends State<DashboardPage> {
 Timer? clock; DateTime now=DateTime.now();
 final zipCtl=TextEditingController(text:'08846');
 bool loading=false; String? weatherError; Map<String,dynamic>? weather; String ground='Middlesex, NJ';
 @override void initState(){super.initState();clock=Timer.periodic(const Duration(seconds:1),(_){if(mounted)setState(()=>now=DateTime.now());});}
 @override void dispose(){clock?.cancel();zipCtl.dispose();super.dispose();}
 String get stamp=>'${now.month.toString().padLeft(2,'0')}/${now.day.toString().padLeft(2,'0')}/${now.year}  ${now.hour%12==0?12:now.hour%12}:${now.minute.toString().padLeft(2,'0')} ${now.hour>=12?'PM':'AM'}';
 Future<void> loadWeather() async {
  final zip=zipCtl.text.trim();
  if(!RegExp(r'^\d{5}$').hasMatch(zip)){setState(()=>weatherError='Enter a valid 5-digit US ZIP code.');return;}
  setState(() { loading=true; weatherError=null; });
  try{
   final geo=await http.get(Uri.https('geocoding-api.open-meteo.com','/v1/search',{'name':zip,'count':'1','language':'en','format':'json'}));
   if(geo.statusCode!=200)throw Exception('Location lookup failed');
   final gj=jsonDecode(geo.body) as Map<String,dynamic>; final results=(gj['results'] as List?)??[];
   if(results.isEmpty)throw Exception('ZIP code not found. Try another ZIP.');
   final loc=results.first as Map<String,dynamic>;
   final lat=(loc['latitude'] as num).toDouble(), lon=(loc['longitude'] as num).toDouble();
   final fc=await http.get(Uri.https('api.open-meteo.com','/v1/forecast',{'latitude':'$lat','longitude':'$lon','current':'temperature_2m,apparent_temperature,relative_humidity_2m,precipitation,weather_code,wind_speed_10m','daily':'temperature_2m_max,temperature_2m_min,precipitation_probability_max','temperature_unit':'fahrenheit','wind_speed_unit':'mph','timezone':'auto','forecast_days':'7'}));
   if(fc.statusCode!=200)throw Exception('Weather service unavailable');
   final data=jsonDecode(fc.body) as Map<String,dynamic>;
   if(mounted)setState(() { weather=data; ground='${loc['name']}, ${loc['admin1']??''}'; loading=false; });
  }catch(e){if(mounted)setState(() { weatherError=e.toString().replaceFirst('Exception: ',''); loading=false; });}
 }
 @override Widget build(BuildContext context) {
  final current=weather?['current'] as Map<String,dynamic>?; final daily=weather?['daily'] as Map<String,dynamic>?;
  return ListView(padding:const EdgeInsets.all(16),children:[
   Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff063d35),Color(0xff087b5b),Color(0xff11a879)]),borderRadius:BorderRadius.circular(26)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('YOUR CRICKET HUB',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.bold,letterSpacing:1.5)),
    const SizedBox(height:8),const Text('Game on.',style:TextStyle(color:Colors.white,fontSize:34,fontWeight:FontWeight.w900)),
    const Text('Teams, players, scores and match moments — all in one place.',style:TextStyle(color:Colors.white70)),
    const SizedBox(height:18),Row(children:[const Icon(Icons.schedule,color:Colors.white70,size:17),const SizedBox(width:7),Expanded(child:Text(stamp,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600)))])
   ])),
   const SizedBox(height:18),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('Ground weather',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800)),const Icon(Icons.cloud_outlined)]),
   Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text('US ZIP code',style:Theme.of(context).textTheme.labelLarge),
    Row(children:[Expanded(child:TextField(controller:zipCtl,keyboardType:TextInputType.number,maxLength:5,decoration:const InputDecoration(counterText:'',hintText:'e.g. 08846'))),const SizedBox(width:8),FilledButton(onPressed:loading?null:loadWeather,child:loading?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Text('Get weather'))]),
    if(weatherError!=null)Text(weatherError!,style:TextStyle(color:Theme.of(context).colorScheme.error)),
    if(current!=null)...[
     const SizedBox(height:8),Text(ground,style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),
     Row(children:[Text('${(current['temperature_2m'] as num).round()}°F',style:Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(width:12),Expanded(child:Text('Feels like ${(current['apparent_temperature'] as num).round()}°F\nHumidity ${current['relative_humidity_2m']}%  •  Wind ${current['wind_speed_10m']} mph'))]),
     Text('Precipitation: ${current['precipitation']} mm',style:Theme.of(context).textTheme.bodySmall),
     if(daily!=null)...[const SizedBox(height:10),const Text('7-day forecast',style:TextStyle(fontWeight:FontWeight.bold)),...List.generate((daily['time'] as List).length,(i)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:Text('${(daily['time'] as List)[i]}',style:const TextStyle(fontSize:12)),title:Text('${(daily['temperature_2m_min'] as List)[i]}° – ${(daily['temperature_2m_max'] as List)[i]}°F'),trailing:Text('Rain ${(daily['precipitation_probability_max'] as List)[i]}%')))]
    ] else const Text('Enter the cricket ground ZIP code to see current conditions and a seven-day forecast.')
   ]))),
   const SizedBox(height:12),Text('Quick access',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800)),
   _dashboardAction(context,icon:Icons.groups_rounded,color:const Color(0xff58b9ff),title:'Registered players',subtitle:'View player profiles and photos',onTap:()=>widget.onNavigate(1)),
   _dashboardAction(context,icon:Icons.person_add_alt_1_rounded,color:const Color(0xff62e0bd),title:'Player registration',subtitle:'Register a player and add a profile photo',onTap:()=>widget.onNavigate(2)),
   _dashboardAction(context,icon:Icons.scoreboard_rounded,color:const Color(0xff6d9dff),title:'Live scoring / Umpire',subtitle:'Open the live match scoring console',onTap:()=>widget.onNavigate(4)),
   _dashboardAction(context,icon:Icons.video_library_rounded,color:const Color(0xffffb85c),title:'Recording & DRS',subtitle:'Record clips, review slow motion and DRS',onTap:()=>widget.onNavigate(4)),
   _dashboardAction(context,icon:Icons.auto_awesome_rounded,color:const Color(0xffbd83ff),title:'AI Cricket Coach',subtitle:'Match insights, player form and commentary',onTap:()=>widget.onNavigate(5))
  ]);
 }
}

Widget _dashboardAction(BuildContext context,{required IconData icon,required Color color,required String title,required String subtitle,required VoidCallback onTap}) => Card(
 child:InkWell(
  borderRadius:BorderRadius.circular(22),
  onTap:onTap,
  child:Padding(
   padding:const EdgeInsets.symmetric(horizontal:15,vertical:13),
   child:Row(children:[
    Container(width:43,height:43,decoration:BoxDecoration(shape:BoxShape.circle,color:color.withValues(alpha:.14),border:Border.all(color:color.withValues(alpha:.7))),child:Icon(icon,color:color,size:22)),
    const SizedBox(width:13),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(title,style:const TextStyle(color:Color(0xffedf5ff),fontWeight:FontWeight.w800,fontSize:14)),
     const SizedBox(height:3),
     Text(subtitle,style:const TextStyle(color:Color(0xff9eb4c9),fontSize:11)),
    ])),
    const Icon(Icons.chevron_right,color:Color(0xff8aa9c5)),
   ]),
  ),
 ),
);

Future<String?> askText(BuildContext c,String title,[String initial='']) async {
  final ctl=TextEditingController(text:initial);
  return showDialog<String>(context:c,builder:(ctx)=>AlertDialog(title:Text(title),content:TextField(controller:ctl,autofocus:true,decoration:const InputDecoration(hintText:'Enter name')),actions:[
    TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancel')),
    FilledButton(onPressed:()=>Navigator.pop(ctx,ctl.text.trim()),child:const Text('Save'))]));
}
class TeamsPage extends StatefulWidget { const TeamsPage({super.key}); @override State<TeamsPage> createState()=>_TeamsPageState(); }
class _TeamsPageState extends State<TeamsPage> {
 List<Map<String,Object?>> events=[];
 List<Map<String,Object?>> profiles=[];
 final Map<int,List<Map<String,Object?>>> members={};
 bool loading=true;
 @override void initState(){super.initState();load();}
 Future<void> load() async {
  setState(()=>loading=true);
  final e=await LocalStore.events();
  final p=await LocalStore.profiles();
  final Map<int,List<Map<String,Object?>>> m={};
  for(final event in e){final id=event['id'] as int; m[id]=await LocalStore.teamMembers(id);}
  if(mounted)setState(() { events=e; profiles=p; members..clear()..addAll(m); loading=false; });
 }
 Widget _playerTile(Map<String,Object?> player){
  final path=player['photoPath'] as String?;
  final has=path!=null&&path.isNotEmpty&&File(path).existsSync();
  return ListTile(
   dense:true,
   leading:has?CircleAvatar(radius:20,backgroundImage:FileImage(File(path))):_defaultPlayerDp(radius:20),
   title:Text('${player['firstName']??''} ${player['lastName']??''}'.trim(),style:const TextStyle(fontWeight:FontWeight.w800)),
   subtitle:Text((player['email']??'Registered player').toString(),maxLines:1,overflow:TextOverflow.ellipsis),
  );
 }
 Widget _teamCard(String name,List<Map<String,Object?>> roster,Color accent){
  return Container(
   margin:const EdgeInsets.only(top:8),padding:const EdgeInsets.all(12),
   decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff10243d),Color(0xff0b1b30)]),borderRadius:BorderRadius.circular(19),border:Border.all(color:accent.withValues(alpha:.65))),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Container(width:38,height:38,decoration:BoxDecoration(shape:BoxShape.circle,color:accent.withValues(alpha:.16),border:Border.all(color:accent)),child:Icon(Icons.shield_outlined,color:accent)),const SizedBox(width:10),Expanded(child:Text(name,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900))),Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),decoration:BoxDecoration(color:accent.withValues(alpha:.14),borderRadius:BorderRadius.circular(20)),child:Text('${roster.length} players',style:TextStyle(color:accent,fontSize:10,fontWeight:FontWeight.w900)))]),
    const Divider(height:18),
    if(roster.isEmpty)const Text('No players assigned to this team yet.',style:TextStyle(color:Color(0xff9eb4c9),fontSize:12)) else ...roster.map(_playerTile),
   ]),
  );
 }
 @override Widget build(BuildContext c)=>RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(15),children:[
  Row(children:[Expanded(child:Text('Teams & squads',style:Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900))),IconButton(onPressed:load,icon:const Icon(Icons.refresh),tooltip:'Refresh teams')]),
  const Text('Event team rosters and registered player profiles.',style:TextStyle(color:Color(0xffa8bdca))),
  if(loading)const Padding(padding:EdgeInsets.all(25),child:Center(child:CircularProgressIndicator())),
  if(!loading&&events.isEmpty)Container(margin:const EdgeInsets.only(top:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xff10243d),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xff2d5678))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.groups_2_outlined,color:Color(0xff59d7ff),size:30),const SizedBox(height:8),const Text('No event squads yet',style:TextStyle(fontWeight:FontWeight.w900,fontSize:16)),const Text('Create an event, collect YES votes and assign players to Team 1 and Team 2. The squads will appear here.') ])),
  ...events.map((event){final id=event['id'] as int;final all=members[id]??[];final team1=all.where((m)=>m['teamNo']==1).toList();final team2=all.where((m)=>m['teamNo']==2).toList();
   Map<String,Object?> profileFor(Map<String,Object?> m){final id=m['profileId'];return profiles.firstWhere((p)=>p['id']==id,orElse:()=>{'firstName':m['firstName'],'lastName':m['lastName'],'photoPath':m['photoPath']});}
   return Container(margin:const EdgeInsets.only(top:14),padding:const EdgeInsets.all(13),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff132b47),Color(0xff0b1a2d)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:const Color(0xff2d75a8))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text((event['title']??'Cricket event').toString(),style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900)),
    const SizedBox(height:3),Text('${event['ground']??'Ground'}  •  ${event['eventDate']??''}  •  ${event['eventTime']??''}',style:const TextStyle(color:Color(0xff9eb8cc),fontSize:11)),
    _teamCard((event['team1Name']??'Team 1').toString(),team1.map(profileFor).toList(),const Color(0xff59d7ff)),
    _teamCard((event['team2Name']??'Team 2').toString(),team2.map(profileFor).toList(),const Color(0xffa98aff)),
   ]));
  }),
  if(profiles.isNotEmpty)...[const SizedBox(height:16),Text('Registered players (${profiles.length})',style:Theme.of(c).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w900)),...profiles.map(_playerTile)]
 ]));
}

class RegistrationPage extends StatefulWidget { const RegistrationPage({super.key}); @override State<RegistrationPage> createState()=>_RegistrationPageState(); }
class _RegistrationPageState extends State<RegistrationPage> {
 final first=TextEditingController(),last=TextEditingController(),email=TextEditingController(),phone=TextEditingController(),ground=TextEditingController();
 String? photo; List<Map<String,Object?>> rows=[];
 @override void initState(){super.initState();load();}
 @override void dispose(){first.dispose();last.dispose();email.dispose();phone.dispose();ground.dispose();super.dispose();}
 Future<void> load()async{rows=await LocalStore.profiles();if(mounted)setState((){});}
 Future<String?> _pickPhoto()async{final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:82,maxWidth:1200);if(x==null)return null;final dir=await getApplicationDocumentsDirectory();final saved=p.join(dir.path,'player_${DateTime.now().millisecondsSinceEpoch}${p.extension(x.path)}');await File(x.path).copy(saved);return saved;}
 Future<void> choosePhoto()async{final saved=await _pickPhoto();if(saved!=null&&mounted)setState(()=>photo=saved);}
 Future<void> register()async{
  if(first.text.trim().isEmpty||last.text.trim().isEmpty||!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.text.trim())){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('First name, last name and valid email are required.')));return;}
  try{await LocalStore.addProfile({'firstName':first.text.trim(),'lastName':last.text.trim(),'email':email.text.trim().toLowerCase(),'phone':phone.text.trim().isEmpty?null:phone.text.trim(),'photoPath':photo,'preferredGround':ground.text.trim().isEmpty?null:ground.text.trim(),'created':DateTime.now().toIso8601String()});first.clear();last.clear();email.clear();phone.clear();ground.clear();setState(()=>photo=null);await load();if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Player profile saved locally.')));}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('This email is already registered on this device.')));}
 }
 Future<void> editProfile(Map<String,Object?> row) async {
  final f = TextEditingController(text: (row['firstName'] ?? '').toString());
  final l = TextEditingController(text: (row['lastName'] ?? '').toString());
  final e = TextEditingController(text: (row['email'] ?? '').toString());
  final ph = TextEditingController(text: (row['phone'] ?? '').toString());
  final g = TextEditingController(text: (row['preferredGround'] ?? '').toString());
  String? path = row['photoPath'] as String?;

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, refresh) => AlertDialog(
        title: const Text('Update player profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () async {
                  final picked = await _pickPhoto();
                  if (picked != null) refresh(() => path = picked);
                },
                child: CircleAvatar(
                  radius: 35,
                  backgroundImage: path != null && File(path!).existsSync()
                      ? FileImage(File(path!))
                      : null,
                  child: path != null && File(path!).existsSync() ? null : _defaultPlayerDp(radius:35),
                ),
              ),
              const SizedBox(height: 12),
              TextField(controller: f, decoration: const InputDecoration(labelText: 'First name *')),
              TextField(controller: l, decoration: const InputDecoration(labelText: 'Last name *')),
              TextField(controller: e, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email *')),
              TextField(controller: ph, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone (optional)')),
              TextField(controller: g, decoration: const InputDecoration(labelText: 'Preferred ground (optional)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save changes')),
        ],
      ),
    ),
  );

  if (result == true && mounted) {
    final validEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e.text.trim());
    if (f.text.trim().isEmpty || l.text.trim().isEmpty || !validEmail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid name and email.')),
      );
    } else {
      try {
        await LocalStore.updateProfile(row['id'] as int, {
          'firstName': f.text.trim(),
          'lastName': l.text.trim(),
          'email': e.text.trim().toLowerCase(),
          'phone': ph.text.trim().isEmpty ? null : ph.text.trim(),
          'preferredGround': g.text.trim().isEmpty ? null : g.text.trim(),
          'photoPath': path,
        });
        await load();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not update profile. Check whether the email is already used.')),
          );
        }
      }
    }
  }

  f.dispose();
  l.dispose();
  e.dispose();
  ph.dispose();
  g.dispose();
 }

 Widget _field(TextEditingController ctl,String label,{TextInputType? type})=>Padding(padding:const EdgeInsets.only(bottom:9),child:TextField(controller:ctl,keyboardType:type,decoration:InputDecoration(labelText:label,isDense:true,prefixIcon:Icon(label.startsWith('Email')?Icons.alternate_email:label.startsWith('Phone')?Icons.phone_outlined:label.startsWith('Preferred')?Icons.place_outlined:Icons.person_outline,size:19))));
 @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(15),children:[
  Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff12365a),Color(0xff0b1c32)],begin:Alignment.topLeft,end:Alignment.bottomRight),borderRadius:BorderRadius.circular(23),border:Border.all(color:const Color(0xff328ac5))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[Container(width:42,height:42,decoration:BoxDecoration(shape:BoxShape.circle,color:const Color(0xff36cfff).withValues(alpha:.14),border:Border.all(color:const Color(0xff36cfff))),child:const Icon(Icons.person_add_alt_1,color:Color(0xff59d7ff))),const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('PLAYER PROFILE',style:TextStyle(color:Color(0xff59d7ff),fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2)),Text('Player registration',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900))]))]),
   const SizedBox(height:6),const Text('First name, last name and email are required. Phone and photo are optional.',style:TextStyle(color:Color(0xffa9bfd0),fontSize:11)),
   const SizedBox(height:15),Center(child:GestureDetector(onTap:choosePhoto,child:Container(width:86,height:86,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(colors:[Color(0xff175b91),Color(0xff103454)]),border:Border.all(color:const Color(0xff59d7ff),width:1.7),boxShadow:[BoxShadow(color:const Color(0xff168fe8).withValues(alpha:.18),blurRadius:14)]),child:photo!=null&&File(photo!).existsSync()?ClipOval(child:Image.file(File(photo!),fit:BoxFit.cover)):_defaultPlayerDp(radius:43)))),
   Center(child:TextButton.icon(onPressed:choosePhoto,icon:const Icon(Icons.photo_library_outlined,size:17),label:const Text('Add player photo'))),
   _field(first,'First name *'),_field(last,'Last name *'),_field(email,'Email *',type:TextInputType.emailAddress),_field(phone,'Phone (optional)',type:TextInputType.phone),_field(ground,'Preferred ground (optional)'),
   const SizedBox(height:3),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:register,icon:const Icon(Icons.person_add_alt_1),label:const Text('Save player profile')))
  ])),
  const SizedBox(height:17),Row(children:[Expanded(child:Text('Registered players',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900))),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:const Color(0xff143b5d),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xff328ac5))),child:Text('${rows.length}',style:const TextStyle(color:Color(0xff59d7ff),fontWeight:FontWeight.w900)))]),
  if(rows.isEmpty)const Padding(padding:EdgeInsets.all(16),child:Text('No player profiles registered on this device yet.')),
  ...rows.map((r){final path=r['photoPath'] as String?;final has=path!=null&&path.isNotEmpty&&File(path).existsSync();return Container(margin:const EdgeInsets.only(top:8),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff122943),Color(0xff0c1d31)]),borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xff2c5878))),child:ListTile(leading:has?CircleAvatar(radius:23,backgroundImage:FileImage(File(path))):_defaultPlayerDp(radius:23),title:Text('${r['firstName']} ${r['lastName']}',style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:Text('${r['email']}\n${r['phone']??'No phone'}',style:const TextStyle(fontSize:11,color:Color(0xffa8bdca))),isThreeLine:true,trailing:IconButton(tooltip:'Update profile',onPressed:()=>editProfile(r),icon:const Icon(Icons.edit_outlined,color:Color(0xff59d7ff)))));})
 ]);
}

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});
  @override State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  List<Map<String,Object?>> eventRows = [];
  List<Map<String,Object?>> playerRows = [];
  bool loading = true;

  @override void initState() { super.initState(); refresh(); }
  Future<void> refresh() async {
    final e = await LocalStore.events();
    final p = await LocalStore.profiles();
    if (mounted) setState(() { eventRows=e; playerRows=p; loading=false; });
  }

  Future<void> createEvent() async {
    final title = TextEditingController();
    final ground = TextEditingController();
    final team1 = TextEditingController(text:'Team 1');
    final team2 = TextEditingController(text:'Team 2');
    DateTime date = DateTime.now().add(const Duration(days:1));
    TimeOfDay time = const TimeOfDay(hour:9,minute:0);
    final ok = await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,setD)=>AlertDialog(
      title: const Text('Create cricket event'),
      content: SingleChildScrollView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:title,decoration:const InputDecoration(labelText:'Event name')),
        TextField(controller:ground,decoration:const InputDecoration(labelText:'Ground / location')),
        const SizedBox(height:8),
        TextField(controller:team1,decoration:const InputDecoration(labelText:'Team 1 name')),
        TextField(controller:team2,decoration:const InputDecoration(labelText:'Team 2 name')),
        const SizedBox(height:12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.schedule),
          title: const Text('Start time'),
          subtitle: Text(time.format(ctx)),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () async {
            FocusScope.of(ctx).unfocus();
            final t = await showTimePicker(context: ctx, initialTime: time);
            if (t != null) setD(() => time = t);
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_month),
          title: const Text('Event date'),
          subtitle: Text('${date.month.toString().padLeft(2,'0')}/${date.day.toString().padLeft(2,'0')}/${date.year}'),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () async {
            FocusScope.of(ctx).unfocus();
            final d = await showDatePicker(
              context: ctx,
              initialDate: date,
              firstDate: DateTime.now().subtract(const Duration(days:365)),
              lastDate: DateTime.now().add(const Duration(days:730)),
            );
            if (d != null) setD(() => date = d);
          },
        ),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Create'))],
    )));
    if (!mounted) {
      title.dispose();
      ground.dispose();
      team1.dispose();
      team2.dispose();
      return;
    }
    if(ok==true && title.text.trim().isNotEmpty && ground.text.trim().isNotEmpty){
      final eventTime = '${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}';
      await LocalStore.addEvent({'title':title.text.trim(),'ground':ground.text.trim(),'eventDate':'${date.year.toString().padLeft(4,'0')}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}','eventTime':eventTime,'team1Name':team1.text.trim().isEmpty?'Team 1':team1.text.trim(),'team2Name':team2.text.trim().isEmpty?'Team 2':team2.text.trim(),'created':DateTime.now().toIso8601String()});
      if (mounted) await refresh();
    }
    title.dispose(); ground.dispose(); team1.dispose(); team2.dispose();
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      body: loading ? const Center(child:CircularProgressIndicator()) : ListView(padding:const EdgeInsets.all(14),children:[
        Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
          Text('Cricket events',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800)),
          Wrap(spacing:4,children:[IconButton(tooltip:'Refresh registered players and events',onPressed:refresh,icon:const Icon(Icons.refresh)),FilledButton.icon(onPressed:createEvent,icon:const Icon(Icons.add),label:const Text('Create event'))])
        ]),
        const SizedBox(height:8),
        if(playerRows.isEmpty) const Card(child:Padding(padding:EdgeInsets.all(14),child:Text('Register players first. Then create an event and record their availability votes.'))),
        if(eventRows.isEmpty) const Card(child:Padding(padding:EdgeInsets.all(18),child:Text('No events yet. Create an event with a date, start time and ground.'))),
        ...eventRows.map((e)=>EventCard(event:e,players:playerRows,onChanged:refresh))
      ]),
    );
  }
}

String _displayEventDate(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${months[parsed.month - 1]} ${parsed.day}, ${parsed.year}';
}

String _displayEventTime(String raw) {
  final parts = raw.split(':');
  if (parts.length != 2) return raw;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return raw;
  final h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h:${minute.toString().padLeft(2, '0')} ${hour >= 12 ? 'PM' : 'AM'}';
}

class EventCard extends StatefulWidget {
  final Map<String,Object?> event;
  final List<Map<String,Object?>> players;
  final Future<void> Function() onChanged;
  const EventCard({super.key,required this.event,required this.players,required this.onChanged});
  @override State<EventCard> createState()=>_EventCardState();
}
class _EventCardState extends State<EventCard> {
  List<Map<String,Object?>> voteRows=[];
  List<Map<String,Object?>> teamRows=[];
  List<Map<String,Object?>> playerRows=[];
  bool playersLoading=true;
  String team1='Team 1',team2='Team 2';
  int get eventId=>widget.event['id'] as int;
  @override void initState(){
    super.initState();
    team1=(widget.event['team1Name'] as String?)??'Team 1';
    team2=(widget.event['team2Name'] as String?)??'Team 2';
    load();
  }
  @override void didUpdateWidget(covariant EventCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.players != widget.players) {
      setState(() { playerRows = widget.players; });
      load();
    }
  }
  Future<void> load() async {
    final profiles = await LocalStore.profiles();
    final v=await LocalStore.votes(eventId);
    final t=await LocalStore.teamMembers(eventId);
    if (mounted) {
      setState(() {
        playerRows = profiles;
        voteRows = v;
        teamRows = t;
        playersLoading = false;
      });
    }
  }
  String playerName(Map<String,Object?> p)=>'${p['firstName']} ${p['lastName']}';
  String voteFor(int id) {
    for (final row in voteRows) {
      if (row['profileId'] == id) return row['vote'] as String;
    }
    return 'Pending';
  }
  Future<void> vote(int profileId,String value)async{await LocalStore.setVote(eventId,profileId,value);await load();}
  Future<void> addManualPlayer() async {
    final first=TextEditingController();
    final last=TextEditingController();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Add player manually'),
      content:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:first,autofocus:true,decoration:const InputDecoration(labelText:'First name')),
        TextField(controller:last,decoration:const InputDecoration(labelText:'Last name')),
      ]),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Add player'))
      ],
    ));
    if(ok==true && first.text.trim().isNotEmpty && last.text.trim().isNotEmpty) {
      final stamp=DateTime.now().microsecondsSinceEpoch;
      try {
        final id=await LocalStore.addProfile({
          'firstName':first.text.trim(),'lastName':last.text.trim(),
          'email':'manual_$stamp@local.invalid','phone':null,'photoPath':null,
          'preferredGround':widget.event['ground'],'created':DateTime.now().toIso8601String()
        });
        await LocalStore.setVote(eventId,id,'YES');
        await widget.onChanged();
        await load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Player added and marked YES for this event.')),
          );
        }
      } catch(e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not add player: $e')),
          );
        }
      }
    }
    first.dispose();last.dispose();
  }
  Future<void> shareInvitation() async {
    final title=widget.event['title'] as String;
    final ground=widget.event['ground'] as String;
    final date=widget.event['eventDate'] as String;
    final time=widget.event['eventTime'] as String;
    final message='🏏 CricketPro Live – Match Invitation\\n'
      '$title\\n'
      'Ground: $ground\\n'
      'Date: $date\\n'
      'Start: $time\\n'
      'Teams: $team1 vs $team2\\n\\n'
      'Install CricketPro Live: https://github.com/karthickvidyut/CricketProLive/releases\\n'
      'Open the app and register your availability for this event.';
    final uri=Uri.https('wa.me','/',{'text':message});
    try {
      final opened=await launchUrl(uri,mode:LaunchMode.externalApplication);
      if(!opened&&mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('WhatsApp could not be opened.')));
    } catch(e) {
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Unable to open WhatsApp: $e')));
    }
  }
  Future<void> editNames()async{
    final a=TextEditingController(text:team1),b=TextEditingController(text:team2);
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Edit team names'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:a,decoration:const InputDecoration(labelText:'Team 1')),TextField(controller:b,decoration:const InputDecoration(labelText:'Team 2'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Save'))]));
    if(ok==true){team1=a.text.trim().isEmpty?'Team 1':a.text.trim();team2=b.text.trim().isEmpty?'Team 2':b.text.trim();await LocalStore.updateEvent(eventId,{'team1Name':team1,'team2Name':team2});if(mounted)setState((){});}
    a.dispose();b.dispose();
  }
  Future<void> assign(int profileId,int teamNo)async{await LocalStore.assignEventPlayer(eventId,profileId,teamNo);await load();}
  Future<void> rematch()async{await LocalStore.clearEventTeams(eventId);await load();}
  Widget avatar(Map<String,Object?> p,{double radius=18}){final path=p['photoPath'] as String?;final has=path!=null&&path.isNotEmpty&&File(path).existsSync();return has?CircleAvatar(radius:radius,backgroundImage:FileImage(File(path))):_defaultPlayerDp(radius:radius);}
  @override Widget build(BuildContext context){
    final yes=voteRows.where((v)=>v['vote']=='YES').length;
    final no=voteRows.where((v)=>v['vote']=='NO').length;
    final pending=playerRows.length-yes-no;
    final selectedIds=teamRows.map((m)=>m['profileId'] as int).toSet();
    final yesPlayers=playerRows.where((p)=>voteFor(p['id'] as int)=='YES').toList();
    final available=yesPlayers.where((p)=>!selectedIds.contains(p['id'] as int)).toList();
    final team1Players=teamRows.where((m)=>m['teamNo']==1).toList();
    final team2Players=teamRows.where((m)=>m['teamNo']==2).toList();
    final date=(widget.event['eventDate'] as String?)??'';
    final time=(widget.event['eventTime'] as String?)??'';
    return Card(margin:const EdgeInsets.only(top:10),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Expanded(child:Text(widget.event['title'] as String,style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800))),
        IconButton(tooltip:'Share event invitation on WhatsApp',icon:const Icon(Icons.share),onPressed:shareInvitation)
      ]),
      Text('Teams: $team1  vs  $team2',style:Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight:FontWeight.w700)),
      const SizedBox(height:5),
      Row(children:[const Icon(Icons.location_on_outlined,size:17),const SizedBox(width:4),Expanded(child:Text(widget.event['ground'] as String)),IconButton(tooltip:'Local weather',icon:const Icon(Icons.cloud_outlined),onPressed:()async{final uri=Uri.parse('https://www.google.com/search?q=${Uri.encodeComponent('weather ${widget.event['ground']}')}');await launchUrl(uri,mode:LaunchMode.externalApplication);})]),
      Container(
        margin: const EdgeInsets.only(top: 8, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          const Icon(Icons.calendar_month_outlined, size: 19),
          const SizedBox(width: 8),
          Expanded(child: Text(
            date.isEmpty ? 'Date not set' : _displayEventDate(date),
            style: const TextStyle(fontWeight: FontWeight.w700),
          )),
          const Icon(Icons.schedule, size: 18),
          const SizedBox(width: 5),
          Text(time.isEmpty ? 'Time not set' : _displayEventTime(time),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      ),
      const SizedBox(height:8),
      Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[Text('YES $yes',style:const TextStyle(color:Colors.green,fontWeight:FontWeight.bold)),Text('NO $no',style:const TextStyle(color:Colors.red,fontWeight:FontWeight.bold)),Text('Pending $pending')]),
      const Divider(),
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        Expanded(child:Text('Player availability votes (${playerRows.length})',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold))),
        IconButton(tooltip:'Refresh registered players',onPressed:() async { await widget.onChanged(); await load(); },icon:const Icon(Icons.refresh)),
        IconButton(tooltip:'Add player manually',onPressed:addManualPlayer,icon:const Icon(Icons.person_add_alt_1))
      ]),
      if(playersLoading) const Padding(padding:EdgeInsets.all(8),child:Center(child:CircularProgressIndicator())),
      if(!playersLoading && playerRows.isEmpty) const Text('No registered players found on this device. Register a player or add one manually.'),
      ...playerRows.map((p){final v=voteFor(p['id'] as int);return ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:avatar(p),title:Text(playerName(p)),subtitle:Text(v),trailing:Wrap(spacing:2,children:[IconButton(tooltip:'Vote YES',visualDensity:VisualDensity.compact,onPressed:()=>vote(p['id'] as int,'YES'),icon:Icon(Icons.check_circle,color:v=='YES'?Colors.green:Colors.grey)),IconButton(tooltip:'Vote NO',visualDensity:VisualDensity.compact,onPressed:()=>vote(p['id'] as int,'NO'),icon:Icon(Icons.cancel,color:v=='NO'?Colors.red:Colors.grey))]));}),
      const Divider(),
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('Team selection',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),TextButton(onPressed:editNames,child:const Text('Edit team names'))]),
      Text('Drag YES voters into either team. Assigned players disappear from the available list.'),
      const SizedBox(height:8),
      Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Expanded(child:teamDropZone(team1,1,team1Players)),
        const SizedBox(width:8),
        Expanded(child:teamDropZone(team2,2,team2Players))
      ]),
      const SizedBox(height:8),
      Text('Available YES voters (${available.length})',style:const TextStyle(fontWeight:FontWeight.bold)),
      if(available.isEmpty) const Padding(padding:EdgeInsets.all(8),child:Text('No unassigned YES voters.')),
      ...available.map((p)=>Draggable<int>(data:p['id'] as int,feedback:Material(elevation:4,borderRadius:BorderRadius.circular(20),child:Padding(padding:const EdgeInsets.all(8),child:Text(playerName(p)))),childWhenDragging:Opacity(opacity:.35,child:ListTile(dense:true,leading:avatar(p),title:Text(playerName(p)))),child:ListTile(dense:true,leading:avatar(p),title:Text(playerName(p)),trailing:PopupMenuButton<int>(tooltip:'Assign to team',onSelected:(n)=>assign(p['id'] as int,n),itemBuilder:(c)=>[PopupMenuItem(value:1,child:Text(team1)),PopupMenuItem(value:2,child:Text(team2))])))),
      Row(mainAxisAlignment:MainAxisAlignment.end,children:[TextButton.icon(onPressed:rematch,icon:const Icon(Icons.replay),label:const Text('Re-match / Reset teams'))])
    ])));
  }
  Widget teamDropZone(String name,int teamNo,List<Map<String,Object?>> members){
    return DragTarget<int>(onWillAcceptWithDetails:(_)=>true,onAcceptWithDetails:(d)=>assign(d.data,teamNo),builder:(context,candidates,rejected)=>Container(
      constraints:const BoxConstraints(minHeight:100),padding:const EdgeInsets.all(8),
      decoration:BoxDecoration(color:candidates.isNotEmpty?Theme.of(context).colorScheme.primaryContainer:Theme.of(context).colorScheme.surfaceContainerHighest,borderRadius:BorderRadius.circular(14),border:Border.all(color:Theme.of(context).colorScheme.outlineVariant)),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(name,style:const TextStyle(fontWeight:FontWeight.bold)),
        if(members.isEmpty)const Padding(padding:EdgeInsets.symmetric(vertical:12),child:Text('Drop players here',style:TextStyle(fontSize:12))),
        ...members.map((m)=>ListTile(dense:true,contentPadding:EdgeInsets.zero,leading:CircleAvatar(radius:13,child:Text('${members.indexOf(m)+1}')),title:Text('${m['firstName']} ${m['lastName']}',maxLines:1,overflow:TextOverflow.ellipsis),trailing:IconButton(visualDensity:VisualDensity.compact,icon:const Icon(Icons.close,size:17),onPressed:()=>LocalStore.removeEventPlayer(eventId,m['profileId'] as int).then((_)=>load()))))
      ])
    ));
  }
}

class MatchPage extends StatefulWidget{const MatchPage({super.key});@override State<MatchPage> createState()=>_MatchPageState();}
class _MatchPageState extends State<MatchPage>{
 final batCtl=TextEditingController(text:'Home XI'), bowlCtl=TextEditingController(text:'Away XI');
 int overs=5,runs=0,wickets=0,legal=0; List<Delivery> balls=[]; String striker='Batter 1',non='Batter 2',bowler='Bowler 1'; String? videoPath;
 int strikerRuns=0,strikerBalls=0,nonRuns=0,nonBalls=0;
 String openingStriker='Batter 1',openingNon='Batter 2';
 List<Map<String,Object?>> matchEvents=[];
 List<Map<String,Object?>> selectedEventMembers=[];
 int? selectedEventId;
 String battingTeamName='Home XI', bowlingTeamName='Away XI';
 List<String> battingTeamPlayers=[], bowlingTeamPlayers=[];
 final List<String> drsReviews=[];
 final Set<String> dismissedBatters={};
 @override void initState(){super.initState();loadMatchEvents();}
 Future<void> loadMatchEvents() async {
   final rows=await LocalStore.events();
   if(mounted)setState(()=>matchEvents=rows);
 }
 Future<void> loadEventSetup(int id) async {
   final event=matchEvents.firstWhere((e)=>e['id']==id);
   final members=await LocalStore.teamMembers(id);
   final t1=(event['team1Name'] as String?)??'Team 1';
   final t2=(event['team2Name'] as String?)??'Team 2';
   final p1=members.where((m)=>m['teamNo']==1).map((m)=>'${m['firstName']} ${m['lastName']}').toSet().toList();
   final p2=members.where((m)=>m['teamNo']==2).map((m)=>'${m['firstName']} ${m['lastName']}').toSet().toList();
   if(!mounted)return;
   setState((){
     selectedEventId=id;selectedEventMembers=members;
     battingTeamName=t1;bowlingTeamName=t2;
     batCtl.text=t1;bowlCtl.text=t2;
     battingTeamPlayers=p1;bowlingTeamPlayers=p2;
     openingStriker=p1.isNotEmpty?p1[0]:'Batter 1';
     openingNon=p1.length>1?p1[1]:'Batter 2';
     striker=openingStriker;non=openingNon;
     bowler=p2.isNotEmpty?p2[0]:'Bowler 1';
     balls.clear();runs=0;wickets=0;legal=0;_lastBowlerPromptedOver=0;dismissedBatters.clear();
   });
 }
 void changeBattingTeam(String name){
   if(balls.isNotEmpty||selectedEventId==null)return;
   final event=matchEvents.firstWhere((e)=>e['id']==selectedEventId);
   final t1=(event['team1Name'] as String?)??'Team 1';
   final t2=(event['team2Name'] as String?)??'Team 2';
   final teamNo=name==t1?1:2;
   final otherNo=teamNo==1?2:1;
   setState((){
     battingTeamName=name;batCtl.text=name;
     bowlingTeamName=teamNo==1?t2:t1;bowlCtl.text=bowlingTeamName;
     battingTeamPlayers=selectedEventMembers.where((m)=>m['teamNo']==teamNo).map((m)=>'${m['firstName']} ${m['lastName']}').toSet().toList();
     bowlingTeamPlayers=selectedEventMembers.where((m)=>m['teamNo']==otherNo).map((m)=>'${m['firstName']} ${m['lastName']}').toSet().toList();
     openingStriker=battingTeamPlayers.isNotEmpty?battingTeamPlayers[0]:'Batter 1';
     openingNon=battingTeamPlayers.length>1?battingTeamPlayers[1]:'Batter 2';
     striker=openingStriker;non=openingNon;
     bowler=bowlingTeamPlayers.isNotEmpty?bowlingTeamPlayers[0]:'Bowler 1';
     _lastBowlerPromptedOver=0;
   });
 }
 void changeBowlingTeam(String name){
   if(balls.isNotEmpty||selectedEventId==null)return;
   final event=matchEvents.firstWhere((e)=>e['id']==selectedEventId);
   final t1=(event['team1Name'] as String?)??'Team 1';
   final t2=(event['team2Name'] as String?)??'Team 2';
   changeBattingTeam(name==t1?t2:t1);
 }
 Future<void> drsReview() async {
   if(videoPath==null){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Record a delivery clip first, then open DRS review.')));return;}
   await Navigator.push(context,MaterialPageRoute(builder:(_)=>VideoPage(path:videoPath!)));
   if(!mounted)return;
   String decision='Not Out';
   final note=TextEditingController();
   final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
     title:const Text('Manual DRS decision'),
     content:Column(mainAxisSize:MainAxisSize.min,children:[
       const Text('Review the saved clip, then record the umpire decision.'),
       DropdownButtonFormField<String>(initialValue:decision,items:const [DropdownMenuItem(value:'Out',child:Text('Out')),DropdownMenuItem(value:'Not Out',child:Text('Not Out'))],onChanged:(v)=>refresh(()=>decision=v??decision)),
       TextField(controller:note,decoration:const InputDecoration(labelText:'Review notes (optional)'))
     ]),
     actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Save review'))]
   )));
   if(ok==true&&mounted)setState(()=>drsReviews.add('${DateTime.now().toString().substring(0,16)} — $decision${note.text.trim().isEmpty?'':' — ${note.text.trim()}'}'));
   note.dispose();
 }
 int get extras=>balls.fold(0,(a,b)=>a+b.extra);
 String get overText=>'${legal~/6}.${legal%6}';
 void add(String label,String kind,int bat,int extra,int isLegal,int wicket){
  final delivery=Delivery(label,kind,bat,extra,isLegal,wicket,
    bowlerName:bowler,batterName:striker);
  setState(()=>balls.add(delivery));
  recalculate();
  if(isLegal==1 && legal>0 && legal%6==0){
   _maybePromptNextBowler();
  }
 }

 Future<void> _maybePromptNextBowler() async {
  if(!mounted || legal==0 || legal%6!=0 || legal>=overs*6 || bowlingTeamPlayers.isEmpty)return;
  // Avoid opening more than one next-bowler dialog for the same completed over.
  final completedOver=legal~/6;
  if(_lastBowlerPromptedOver>=completedOver)return;
  _lastBowlerPromptedOver=completedOver;
  final options=bowlingTeamPlayers.length>1
    ? bowlingTeamPlayers.where((name)=>name!=bowler).toList()
    : List<String>.from(bowlingTeamPlayers);
  if(options.isEmpty)return;
  String selected=options.first;
  final next=await showDialog<String>(
   context:context,
   barrierDismissible:false,
   builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
    title:Text('Over $completedOver completed'),
    content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
     const Text('Select the bowler for the next over.'),
     const SizedBox(height:12),
     DropdownButtonFormField<String>(
      key:ValueKey('next-bowler-$completedOver'),
      initialValue:selected,
      decoration:const InputDecoration(labelText:'Next bowler'),
      items:options.map((name)=>DropdownMenuItem(value:name,child:Text(name))).toList(),
      onChanged:(value){if(value!=null)refresh(()=>selected=value);},
     ),
    ]),
    actions:[
     TextButton(onPressed:()=>Navigator.pop(ctx,null),child:const Text('Choose later')),
     FilledButton(onPressed:()=>Navigator.pop(ctx,selected),child:const Text('Start next over')),
    ],
   )),
  );
  if(!mounted)return;
  if(next!=null){
   setState(()=>bowler=next);
   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$next will bowl over ${completedOver+1}.')));
  }
 }

 int _lastBowlerPromptedOver=0;

 void recalculate(){
  runs=0;wickets=0;legal=0;
  String current=openingStriker,other=openingNon;
  final batterRuns=<String,int>{for(final p in battingTeamPlayers)p:0,openingStriker:0,openingNon:0};
  final batterBalls=<String,int>{for(final p in battingTeamPlayers)p:0,openingStriker:0,openingNon:0};
  for(final d in balls){
   runs+=d.bat+d.extra;
   wickets+=d.wicket;
   legal+=d.legal;
   final facedBy=d.batterName??current;
   if(d.kind!='wide'){
    batterBalls[facedBy]=(batterBalls[facedBy]??0)+1;
   }
   batterRuns[facedBy]=(batterRuns[facedBy]??0)+d.bat;

   // Rotate strike for odd completed runs, excluding wides' penalty from
   // batter-run rotation. The batter identity is stored on each delivery.
   final batterTotal=d.bat + ((d.kind=='bye'||d.kind=='leg-bye')?d.extra:0);
   if(batterTotal.isOdd){
    final temp=current;current=other;other=temp;
   }

   // Replace the dismissed player at their end of the crease.
   if(d.wicket==1){
    final dismissed=d.dismissedBatter??facedBy;
    final replacement=d.incomingBatter;
    if(replacement!=null && replacement.isNotEmpty){
     if (dismissed == current) {
      current = replacement;
     } else if (dismissed == other) {
      other = replacement;
     }
    }
   }
   // Strike changes at the end of every completed six-legal-ball over.
   if(d.legal==1 && legal%6==0){
    final temp=current;current=other;other=temp;
   }
  }
  striker=current;non=other;
  strikerRuns=batterRuns[striker]??0;strikerBalls=batterBalls[striker]??0;
  nonRuns=batterRuns[non]??0;nonBalls=batterBalls[non]??0;
  if(mounted)setState(()=>{});
 }
 Widget overTracker(BuildContext c){
  final overDeliveries=<Delivery>[];
  final ballsInCurrentOver=legal%6;
  if(ballsInCurrentOver>0){
   int seenLegal=0;
   for(final d in balls.reversed){
    overDeliveries.insert(0,d);
    if(d.legal==1)seenLegal++;
    if(seenLegal>=ballsInCurrentOver)break;
   }
  }
  final legalCount=overDeliveries.where((d)=>d.legal==1).length;
  final currentOverNumber=(legal~/6)+1;
  return Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
    Text('OVER $currentOverNumber • CURRENT OVER',style:Theme.of(c).textTheme.labelLarge?.copyWith(fontWeight:FontWeight.w800,letterSpacing:1)),
    Text('${6-legalCount} legal balls left',style:Theme.of(c).textTheme.labelMedium?.copyWith(color:Theme.of(c).colorScheme.primary,fontWeight:FontWeight.bold))
   ]),
   const SizedBox(height:10),
   Wrap(
    spacing:8,
    runSpacing:8,
    children:List.generate(6,(i){
     final d=i<overDeliveries.length?overDeliveries[i]:null;
     final label=d==null?'${i+1}':d.kind=='wide'?'Wd':d.kind=='no-ball'?'Nb':d.wicket==1?'W':d.bat==0&&d.extra==0?'•':'${d.bat+d.extra}';
     final color=d==null?const Color(0xff71869a):d.wicket==1?const Color(0xffff365d):d.kind=='wide'?const Color(0xffffad32):d.kind=='no-ball'?const Color(0xff398dff):d.bat==6?const Color(0xffb52cff):d.bat==4?const Color(0xff19e69a):const Color(0xff91a5b7);
     return AnimatedContainer(
      duration:const Duration(milliseconds:180),
      width:36,height:36,
      decoration:BoxDecoration(
       shape:BoxShape.circle,
       gradient:d==null?null:LinearGradient(colors:[color.withValues(alpha:.24),color.withValues(alpha:.10)],begin:Alignment.topLeft,end:Alignment.bottomRight),
       color:d==null?const Color(0xff132b40):null,
       border:Border.all(color:color,width:d==null?1:1.7),
       boxShadow:d==null?null:[BoxShadow(color:color.withValues(alpha:.12),blurRadius:8,spreadRadius:1)],
      ),
      alignment:Alignment.center,
      child:Text(label,style:TextStyle(fontWeight:FontWeight.w900,color:d==null?const Color(0xff8da4b8):color,fontSize:12)),
     );
    }),
   ),
   const SizedBox(height:7),
   Text('LEGAL BALLS  $legalCount / 6   •   WD / NB do not use a slot',style:const TextStyle(color:Color(0xff9aafc1),fontSize:10,fontWeight:FontWeight.w700,letterSpacing:.25))
  ])));
 }
 Widget batterTile(BuildContext c,String name,int score,int faced,bool onStrike){return Expanded(child:Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:onStrike?Theme.of(c).colorScheme.primaryContainer:Theme.of(c).colorScheme.surfaceContainerHighest,borderRadius:BorderRadius.circular(16),border:onStrike?Border.all(color:Theme.of(c).colorScheme.primary):null),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[if(onStrike)const Icon(Icons.sports_cricket,size:15),if(onStrike)const SizedBox(width:4),Expanded(child:Text(name,style:const TextStyle(fontWeight:FontWeight.bold),overflow:TextOverflow.ellipsis))]),const SizedBox(height:6),Text('$score',style:Theme.of(c).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900)),Text('$faced balls faced',style:Theme.of(c).textTheme.bodySmall)])));}

 Map<String,Object?> _battingFigures(String player) {
  int r=0,b=0,dots=0,ones=0,twos=0,fours=0,sixes=0;
  for(final d in balls){
   if(d.batterName!=player) continue;
   if(d.kind!='wide') b++;
   r+=d.bat;
   if(d.kind=='run'&&d.bat==0)dots++;
   if(d.bat==1)ones++;
   if(d.bat==2)twos++;
   if(d.bat==4)fours++;
   if(d.bat==6)sixes++;
  }
  return {'runs':r,'balls':b,'dots':dots,'1s':ones,'2s':twos,'4s':fours,'6s':sixes,'sr':b==0?0.0:r*100/b};
 }

 Map<String,Object?> _bowlingFigures(String player) {
  int legalBalls=0,conceded=0,wkts=0,dots=0,ones=0,twos=0,fours=0,sixes=0,wides=0,noBalls=0;
  for(final d in balls){
   if(d.bowlerName!=player)continue;
   legalBalls+=d.legal;
   if(d.kind=='wide'){wides+=d.extra;conceded+=d.extra;}
   else if(d.kind=='no-ball'){noBalls++;conceded+=d.bat+d.extra;}
   else if(d.kind!='bye'&&d.kind!='leg-bye'){conceded+=d.bat+d.extra;}
   if(d.wicket==1&&d.wicketType!='Run out'&&d.wicketType!='Retired hurt')wkts++;
   if(d.kind=='run'&&d.bat==0)dots++;
   if(d.bat==1)ones++;
   if(d.bat==2)twos++;
   if(d.bat==4)fours++;
   if(d.bat==6)sixes++;
  }
  return {'overs':'${legalBalls~/6}.${legalBalls%6}','balls':legalBalls,'runs':conceded,'wickets':wkts,'dots':dots,'1s':ones,'2s':twos,'4s':fours,'6s':sixes,'wd':wides,'nb':noBalls,'econ':legalBalls==0?0.0:conceded*6/legalBalls};
 }

 String? _photoFor(String player){
  for(final m in selectedEventMembers){
   if('${m['firstName']??''} ${m['lastName']??''}'.trim()==player)return m['photoPath'] as String?;
  }
  return null;
 }

 Widget _playerAvatar(String player,{double size=42}){
  final path=_photoFor(player);
  final has=path!=null&&path.isNotEmpty&&File(path).existsSync();
  return has
      ? CircleAvatar(radius:size/2,backgroundImage:FileImage(File(path)))
      : _defaultPlayerDp(radius:size/2);
 }

 Widget _teamLogo(String name, Color accent,{double size=46}) {
  final initials=name.trim().split(RegExp(r'\s+')).where((part)=>part.isNotEmpty).take(2).map((part)=>part[0].toUpperCase()).join();
  return Container(
    width:size,height:size,
    decoration:BoxDecoration(
      shape:BoxShape.circle,
      gradient:LinearGradient(
        colors:[accent.withValues(alpha:.95),accent.withValues(alpha:.42)],
        begin:Alignment.topLeft,end:Alignment.bottomRight,
      ),
      border:Border.all(color:accent.withValues(alpha:.9),width:1.6),
      boxShadow:[BoxShadow(color:accent.withValues(alpha:.20),blurRadius:10,spreadRadius:1)],
    ),
    alignment:Alignment.center,
    child:Text(initials.isEmpty?'XI':initials,style:TextStyle(color:Colors.white,fontSize:size*.30,fontWeight:FontWeight.w900,letterSpacing:.5)),
  );
 }

 Widget _smallStat(String label,String value)=>Container(
  padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),
  decoration:BoxDecoration(color:Colors.white.withValues(alpha:.09),borderRadius:BorderRadius.circular(8)),
  child:Text('$label $value',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w800)),
 );

 Widget _batterScorecard(String player,{required bool onStrike}){
  final f=_battingFigures(player);
  return Expanded(child:Container(
   padding:const EdgeInsets.all(12),
   decoration:BoxDecoration(
    gradient:LinearGradient(
      colors:onStrike?[const Color(0xff1b3550),const Color(0xff10263a)]:[const Color(0xff142b40),const Color(0xff0d2032)],
      begin:Alignment.topLeft,end:Alignment.bottomRight,
    ),
    borderRadius:BorderRadius.circular(17),
    border:Border.all(color:onStrike?const Color(0xff8e9fff):const Color(0xff344e66),width:onStrike?1.5:1),
    boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.12),blurRadius:10,offset:const Offset(0,4))],
   ),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[_playerAvatar(player,size:38),const SizedBox(width:7),Expanded(child:Text(player,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:12),overflow:TextOverflow.ellipsis)),if(onStrike)const Icon(Icons.sports_cricket,color:Color(0xff7df1cb),size:17)]),
    Text(onStrike?'ON STRIKE':'NON-STRIKER',style:TextStyle(color:onStrike?const Color(0xffb7c5ff):const Color(0xff9aafc1),fontSize:9,fontWeight:FontWeight.w900,letterSpacing:.5)),
    const SizedBox(height:8),
    Row(crossAxisAlignment:CrossAxisAlignment.end,children:[Text('${f['runs']}',style:const TextStyle(color:Colors.white,fontSize:28,fontWeight:FontWeight.w900)),const SizedBox(width:5),Padding(padding:const EdgeInsets.only(bottom:4),child:Text('(${f['balls']})',style:const TextStyle(color:Colors.white70))),const Spacer(),Text('SR ${(f['sr'] as double).toStringAsFixed(1)}',style:const TextStyle(color:Color(0xffc0cce0),fontSize:10,fontWeight:FontWeight.w800))]),
    const SizedBox(height:8),
    Wrap(spacing:5,runSpacing:5,children:[_smallStat('0s','${f['dots']}'),_smallStat('1s','${f['1s']}'),_smallStat('2s','${f['2s']}'),_smallStat('4s','${f['4s']}'),_smallStat('6s','${f['6s']}')]),
   ]),
  ));
 }

 Widget _bowlerCard(){
  final f=_bowlingFigures(bowler);
  return Container(
   padding:const EdgeInsets.all(14),
   decoration:BoxDecoration(
      gradient:const LinearGradient(colors:[Color(0xff172c43),Color(0xff0d1f31)],begin:Alignment.topLeft,end:Alignment.bottomRight),
      borderRadius:BorderRadius.circular(18),
      border:Border.all(color:const Color(0xff38516b)),
      boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.12),blurRadius:12,offset:const Offset(0,5))],
    ),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[_playerAvatar(bowler,size:44),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('CURRENT BOWLER',style:TextStyle(color:Colors.white60,fontSize:9,fontWeight:FontWeight.w900,letterSpacing:1)),Text(bowler,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900))])),Text('${f['wickets']}/${f['runs']}',style:const TextStyle(color:Color(0xffd9e4f2),fontSize:22,fontWeight:FontWeight.w900))]),
    const SizedBox(height:12),
    Row(children:[
     Expanded(child:_bowlerMetric('OVERS','${f['overs']}')),
     Expanded(child:_bowlerMetric('ECON',(f['econ'] as double).toStringAsFixed(2))),
     Expanded(child:_bowlerMetric('DOT BALLS','${f['dots']}')),
     Expanded(child:_bowlerMetric('WICKETS','${f['wickets']}')),
    ]),
    const SizedBox(height:10),
    Wrap(spacing:6,runSpacing:5,children:[_smallStat('1s','${f['1s']}'),_smallStat('2s','${f['2s']}'),_smallStat('4s','${f['4s']}'),_smallStat('6s','${f['6s']}'),_smallStat('WD','${f['wd']}'),_smallStat('NB','${f['nb']}')]),
    if(bowlingTeamPlayers.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:DropdownButtonFormField<String>(
     key:ValueKey('current-bowler-$bowler-${balls.length}'),initialValue:bowlingTeamPlayers.contains(bowler)?bowler:null,
     isExpanded:true,
     decoration:InputDecoration(labelText:'Change current bowler',isDense:true,filled:true,fillColor:const Color(0xff142d43),contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:10),border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:Color(0xff42627a))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:const BorderSide(color:Color(0xff42627a)))), 
     items:bowlingTeamPlayers.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
     onChanged:(v){if(v!=null)setState(()=>bowler=v);},
    )),
   ]),
  );
 }

 Widget _bowlerMetric(String label,String value)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(color:Colors.white,fontSize:15,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(color:Colors.white54,fontSize:8,fontWeight:FontWeight.w800))]);

 

 Future<void> wicketDialog() async {
  final available = battingTeamPlayers.where((name) => name != striker && name != non && !dismissedBatters.contains(name)).toList();
  if (available.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add or assign more batting players before recording a wicket.')));
    return;
  }
  String type = 'Caught';
  String dismissed = striker;
  String incoming = available.first;
  final result = await showDialog<Map<String,String>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, refresh) => AlertDialog(
        title: const Text('Record wicket'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Wicket type'),
              items: const ['Caught','Bowled','LBW','Run out','Stumped','Hit wicket','Retired hurt']
                .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => refresh(() => type = v ?? type),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: dismissed,
              decoration: const InputDecoration(labelText: 'Which batter is out?'),
              items: [striker, non].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => refresh(() => dismissed = v ?? dismissed),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: incoming,
              decoration: const InputDecoration(labelText: 'Next batter coming to crease'),
              items: available.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => refresh(() => incoming = v ?? incoming),
            ),
            const SizedBox(height: 8),
            Text('Bowler: $bowler', style: const TextStyle(fontWeight: FontWeight.w600)),
            const Text('Caught / Bowled / LBW / Run out etc. are recorded as separate wicket types.'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, {'type': type, 'dismissed': dismissed, 'incoming': incoming}), child: const Text('Confirm wicket')),
        ],
      ),
    ),
  );
  if (result == null) return;
  setState(() {
    dismissedBatters.add(result['dismissed']!);
    balls.add(Delivery('W', 'wicket', 0, 0, 1, 1,
      wicketType: result['type'],
      dismissedBatter: result['dismissed'],
      incomingBatter: result['incoming'],
      bowlerName: bowler,
      batterName: result['dismissed']));
  });
  recalculate();
  if(legal>0 && legal%6==0) _maybePromptNextBowler();
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${result['dismissed']} out (${result['type']}). ${result['incoming']} comes to the crease.')),
    );
  }
 }

 Future<void> noBallDialog() async {
  // CricketPro custom scoring rule: a no-ball adds zero runs and is not a legal ball.
  add('Nb','no-ball',0,0,0,0);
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
  setState(()=>balls[index]=Delivery('${result['kind']}',result['kind'],result['bat'],result['extra'],result['legal'],result['wicket'],wicketType:old.wicketType,dismissedBatter:old.dismissedBatter,incomingBatter:old.incomingBatter,bowlerName:old.bowlerName??bowler,batterName:old.batterName??striker));
  recalculate();
 }
 void undo(){
  if(balls.isEmpty)return;
  setState(()=>balls.removeLast());
  dismissedBatters
    ..clear()
    ..addAll(balls.where((d)=>d.wicket==1 && d.dismissedBatter!=null).map((d)=>d.dismissedBatter!));
  recalculate();
 }
 Future<void> save()async{
  await LocalStore.saveMatch({'title':'${batCtl.text} vs ${bowlCtl.text}','overs':overs,'batting':batCtl.text,'bowling':bowlCtl.text,'runs':runs,'wickets':wickets,'deliveryCount':legal,'balls':jsonEncode(balls.map((e)=>e.toJson()).toList()),'battingPlayers':jsonEncode(battingTeamPlayers.isNotEmpty?battingTeamPlayers:[openingStriker,openingNon]),'bowlingPlayers':jsonEncode(bowlingTeamPlayers),'created':DateTime.now().toIso8601String()});
  if(!mounted)return;
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Match saved on this device')));
  final saved=await LocalStore.matches();
  if(!mounted||saved.isEmpty)return;
  await Navigator.push(context,MaterialPageRoute(builder:(_)=>MatchSummaryPage(match:saved.first)));
 }
 Future<void> record()async{try{final cams=await availableCameras();if(!mounted)return;if(cams.isEmpty)throw Exception('No camera found');final path=await Navigator.push<String>(context,MaterialPageRoute(builder:(_)=>RecordPage(camera:cams.first)));if(!mounted)return;if(path!=null)setState(()=>videoPath=path);}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Camera unavailable: $e')));}}
 void replay() {if(videoPath==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Record a replay clip first.')));return;}Navigator.push(context,MaterialPageRoute(builder:(_)=>VideoPage(path:videoPath!)));}
 Widget _roundScoreControl(String value,String caption,VoidCallback onTap,{Color accent=const Color(0xff91a5b7),double diameter=54}) {
  return Semantics(
    button:true,
    label:'$value $caption',
    child:InkWell(
      customBorder:const CircleBorder(),
      onTap:onTap,
      child:Container(
        width:diameter,height:diameter,
        decoration:BoxDecoration(
          shape:BoxShape.circle,
          gradient:LinearGradient(
            colors:[accent.withValues(alpha:.34),accent.withValues(alpha:.12)],
            begin:Alignment.topLeft,end:Alignment.bottomRight,
          ),
          border:Border.all(color:accent,width:1.8),
          boxShadow:[BoxShadow(color:accent.withValues(alpha:.13),blurRadius:9,spreadRadius:1)],
        ),
        child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
          Text(value,style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:caption.isEmpty?21:18,height:1)),
          if(caption.isNotEmpty)Text(caption,style:const TextStyle(color:Colors.white70,fontSize:8,fontWeight:FontWeight.w800,height:1.2)),
        ]),
      ),
    ),
  );
 }

 Widget _extraScoreControl(String label,String sub,VoidCallback onTap,{Color accent=const Color(0xff91a5b7),bool wicket=false}) {
  return Semantics(
    button:true,label:'$label $sub',
    child:InkWell(
      borderRadius:BorderRadius.circular(24),
      onTap:onTap,
      child:Container(
        constraints:const BoxConstraints(minWidth:62,minHeight:43),
        padding:const EdgeInsets.symmetric(horizontal:11,vertical:7),
        decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(24),
          gradient:LinearGradient(colors:[accent.withValues(alpha:.30),accent.withValues(alpha:.12)],begin:Alignment.topLeft,end:Alignment.bottomRight),
          border:Border.all(color:accent,width:1.5),
        ),
        child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text(label,style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w900,height:1)),
          if(sub.isNotEmpty)Text(sub,style:const TextStyle(color:Colors.white70,fontSize:8,fontWeight:FontWeight.w800)),
        ]),
      ),
    ),
  );
 }

 @override Widget build(BuildContext c)=>OrientationBuilder(builder:(context,orientation){
   if(orientation==Orientation.landscape){return _buildLandscape(context);}
   return _buildPortrait(context);
 });

 Widget _buildLandscape(BuildContext c){
  Widget panel(Widget child,{EdgeInsets padding=const EdgeInsets.all(10)})=>Container(
   padding:padding,decoration:BoxDecoration(
    gradient:const LinearGradient(colors:[Color(0xff10243b),Color(0xff07172a)],begin:Alignment.topLeft,end:Alignment.bottomRight),
    borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xff287fc0),width:1.1)),child:child);
  return LayoutBuilder(builder:(context,box)=>Padding(
   padding:const EdgeInsets.fromLTRB(8,6,8,8),child:SizedBox(
    height:box.maxHeight-14,child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
     // Left: event and umpire controls.
     Expanded(flex:22,child:SingleChildScrollView(child:Column(children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('MATCH & EVENT',style:TextStyle(color:Color(0xff8feaff),fontWeight:FontWeight.w900,fontSize:12)),
       const SizedBox(height:7),
       if(matchEvents.isNotEmpty)DropdownButtonFormField<int>(initialValue:selectedEventId,isExpanded:true,decoration:const InputDecoration(isDense:true,labelText:'Event'),items:matchEvents.map((e)=>DropdownMenuItem<int>(value:e['id'] as int,child:Text('${e['title']} • ${e['eventDate']}',overflow:TextOverflow.ellipsis))).toList(),onChanged:(v){if(v!=null)loadEventSetup(v);}),
       const SizedBox(height:5),
       Text('${batCtl.text}  vs  ${bowlCtl.text}',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:14)),
       Text('Over $overText / $overs  •  $runs/$wickets',style:const TextStyle(color:Color(0xffa8c0d4),fontSize:11)),
       const SizedBox(height:8),
       DropdownButtonFormField<int>(initialValue:overs,isExpanded:true,decoration:const InputDecoration(isDense:true,labelText:'Overs'),items:[5,6,7,8,9,10].map((v)=>DropdownMenuItem(value:v,child:Text('$v overs'))).toList(),onChanged:(v)=>setState(()=>overs=v??overs)),
      ])),
      const SizedBox(height:8),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('UMPIRE TOOLS',style:TextStyle(color:Color(0xff8feaff),fontWeight:FontWeight.w900,fontSize:12)),
       const SizedBox(height:6),
       SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:undo,icon:const Icon(Icons.undo,size:16),label:const Text('Undo last ball'))),
       SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:record,icon:const Icon(Icons.videocam,size:16),label:const Text('Record clip'))),
       SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:replay,icon:const Icon(Icons.slow_motion_video,size:16),label:const Text('Slow replay'))),
       SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:drsReview,icon:const Icon(Icons.gavel,size:16),label:const Text('DRS review'))),
       SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:save,icon:const Icon(Icons.save,size:16),label:const Text('Save match'))),
      ])),
     ]))),
     const SizedBox(width:8),
     // Centre: live score, player cards and scorecards.
     Expanded(flex:48,child:SingleChildScrollView(child:Column(children:[
      panel(Column(children:[
       Row(children:[_teamLogo(batCtl.text,const Color(0xff65cfff),size:35),const SizedBox(width:7),Expanded(child:Text(batCtl.text,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:15),overflow:TextOverflow.ellipsis)),Text('$runs/$wickets',style:const TextStyle(fontSize:30,fontWeight:FontWeight.w900,color:Colors.white)),const SizedBox(width:7),Expanded(child:Text(bowlCtl.text,textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:14),overflow:TextOverflow.ellipsis)),_teamLogo(bowlCtl.text,const Color(0xffb77bff),size:35)]),
       Text('$overText / $overs overs   •   Extras $extras',style:const TextStyle(color:Color(0xff9dc4df),fontSize:11,fontWeight:FontWeight.w700)),
       const SizedBox(height:8),Row(children:[Expanded(child:_batterScorecard(striker,onStrike:true)),const SizedBox(width:7),Expanded(child:_batterScorecard(non,onStrike:false))]),
       const SizedBox(height:7),_bowlerCard(),
      ])),
      const SizedBox(height:8),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       Row(children:[const Text('THIS OVER',style:TextStyle(fontWeight:FontWeight.w900,fontSize:12)),const Spacer(),Text('${legal==0?6:(legal%6==0?0:6-legal%6)} legal balls remaining',style:const TextStyle(color:Color(0xff69e4c4),fontSize:10,fontWeight:FontWeight.w800))]),
       const SizedBox(height:7),overTracker(c),
      ])),
      const SizedBox(height:8),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('BATTING SCORECARD',style:TextStyle(color:Color(0xff8feaff),fontWeight:FontWeight.w900,fontSize:12)),
       const SizedBox(height:5),
       ...battingTeamPlayers.map((name){final f=_battingFigures(name);final out=dismissedBatters.contains(name);return Padding(padding:const EdgeInsets.symmetric(vertical:3),child:Row(children:[_playerAvatar(name,size:24),const SizedBox(width:5),Expanded(flex:4,child:Text('$name${out?' • OUT':(name==striker||name==non)?' • NOT OUT':''}',maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700))),for(final v in ['${f['runs']}','${f['balls']}','${f['4s']}','${f['6s']}'])Expanded(child:Text(v,textAlign:TextAlign.end,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700)))]));}),
      ])),
     ]))),
     const SizedBox(width:8),
     // Right: fast ball entry controls.
     Expanded(flex:25,child:SingleChildScrollView(child:Column(children:[
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('RECORD BALL',style:TextStyle(color:Color(0xff8feaff),fontWeight:FontWeight.w900,fontSize:13)),
       const SizedBox(height:8),
       Wrap(alignment:WrapAlignment.spaceEvenly,spacing:5,runSpacing:6,children:[
        _roundScoreControl('0','DOT',()=>add('0','run',0,0,1,0),diameter:42),_roundScoreControl('1','RUN',()=>add('1','run',1,0,1,0),diameter:42),_roundScoreControl('2','RUN',()=>add('2','run',2,0,1,0),diameter:42),_roundScoreControl('3','RUN',()=>add('3','run',3,0,1,0),diameter:42),_roundScoreControl('4','FOUR',()=>add('4','run',4,0,1,0),accent:const Color(0xff18d99a),diameter:42),_roundScoreControl('6','SIX',()=>add('6','run',6,0,1,0),accent:const Color(0xffb52cff),diameter:42),
       ]),
       const Divider(color:Color(0xff294c68)),
       const Text('EXTRAS',style:TextStyle(fontWeight:FontWeight.w900,fontSize:11)),
       Wrap(spacing:5,runSpacing:5,children:[
        _extraScoreControl('WD','+1',()=>add('Wd','wide',0,1,0,0),accent:const Color(0xffffad32)),_extraScoreControl('NB','0',()=>add('Nb','no-ball',0,0,0,0),accent:const Color(0xff398dff)),_extraScoreControl('B','+1',()=>add('B','bye',0,1,1,0)),_extraScoreControl('LB','+1',()=>add('Lb','leg-bye',0,1,1,0)),
       ]),
       const SizedBox(height:5),
       SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:wicketDialog,icon:const Icon(Icons.sports_cricket,size:16),label:const Text('Wicket • select type'),style:FilledButton.styleFrom(backgroundColor:const Color(0xffa82b52)))),
       SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:()=>add('P','penalty',0,5,0,0),icon:const Icon(Icons.add,size:16),label:const Text('Penalty +5'))),
      ])),
      const SizedBox(height:8),
      panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('CURRENT PLAYERS',style:TextStyle(color:Color(0xff8feaff),fontWeight:FontWeight.w900,fontSize:12)),
       DropdownButtonFormField<String>(key:ValueKey('land-striker-$striker-${balls.length}'),initialValue:battingTeamPlayers.contains(striker)?striker:null,isExpanded:true,decoration:InputDecoration(isDense:true,labelText:'Striker',prefixIcon:Padding(padding:const EdgeInsets.all(7),child:_playerAvatar(striker,size:18))),items:battingTeamPlayers.where((v)=>v!=non).map((v)=>DropdownMenuItem(value:v,child:Row(children:[_playerAvatar(v,size:16),const SizedBox(width:8),Expanded(child:Text(v,overflow:TextOverflow.ellipsis))]))).toList(),onChanged:(v){if(v!=null)setState(()=>striker=v);}),
       DropdownButtonFormField<String>(key:ValueKey('land-non-$non-${balls.length}'),initialValue:battingTeamPlayers.contains(non)?non:null,isExpanded:true,decoration:InputDecoration(isDense:true,labelText:'Non-striker',prefixIcon:Padding(padding:const EdgeInsets.all(7),child:_playerAvatar(non,size:18))),items:battingTeamPlayers.where((v)=>v!=striker).map((v)=>DropdownMenuItem(value:v,child:Row(children:[_playerAvatar(v,size:16),const SizedBox(width:8),Expanded(child:Text(v,overflow:TextOverflow.ellipsis))]))).toList(),onChanged:(v){if(v!=null)setState(()=>non=v);}),
       DropdownButtonFormField<String>(key:ValueKey('land-bowler-$bowler-${balls.length}'),initialValue:bowlingTeamPlayers.contains(bowler)?bowler:null,isExpanded:true,decoration:InputDecoration(isDense:true,labelText:'Bowler',prefixIcon:Padding(padding:const EdgeInsets.all(7),child:_playerAvatar(bowler,size:18))),items:bowlingTeamPlayers.map((v)=>DropdownMenuItem(value:v,child:Row(children:[_playerAvatar(v,size:16),const SizedBox(width:8),Expanded(child:Text(v,overflow:TextOverflow.ellipsis))]))).toList(),onChanged:(v){if(v!=null)setState(()=>bowler=v);}),
      ])),
     ]))),
    ]))));
 }

 Widget _buildPortrait(BuildContext c)=>ListView(padding:const EdgeInsets.all(14),children:[
   Row(
     children: [
       Expanded(
         child: Container(
           padding: const EdgeInsets.all(13),
           decoration: BoxDecoration(
             gradient: const LinearGradient(colors: [Color(0xff12365a), Color(0xff0b1c32)]),
             borderRadius: BorderRadius.circular(19),
             border: Border.all(color: const Color(0xff2688c7)),
           ),
           child: Row(
             children: [
               Container(
                 width: 40,
                 height: 40,
                 decoration: BoxDecoration(
                   shape: BoxShape.circle,
                   color: const Color(0xff1b5c8c),
                   border: Border.all(color: const Color(0xff59d7ff)),
                 ),
                 child: const Icon(Icons.sports_cricket, color: Color(0xff8ce8ff)),
               ),
               const SizedBox(width: 10),
               const Expanded(
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text('CRICKETPRO LIVE', style: TextStyle(color: Color(0xff59d7ff), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
                     Text('Umpire scoring console', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                   ],
                 ),
               ),
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                 decoration: BoxDecoration(
                   color: const Color(0xff4b1428),
                   borderRadius: BorderRadius.circular(20),
                   border: Border.all(color: const Color(0xffff6681)),
                 ),
                 child: const Row(
                   children: [
                     Icon(Icons.circle, color: Color(0xffff6681), size: 7),
                     SizedBox(width: 5),
                     Text('LIVE', style: TextStyle(color: Color(0xffffa0b0), fontSize: 9, fontWeight: FontWeight.w900)),
                   ],
                 ),
               ),
             ],
           ),
         ),
       ),
       IconButton(tooltip: 'Reload events', onPressed: loadMatchEvents, icon: const Icon(Icons.refresh)),
     ],
   ),
  const SizedBox(height:10),
  if(matchEvents.isNotEmpty) DropdownButtonFormField<int>(
    initialValue:selectedEventId,
    decoration:const InputDecoration(labelText:'Select event (optional)',prefixIcon:Icon(Icons.event)),
    items:matchEvents.map((e)=>DropdownMenuItem<int>(value:e['id'] as int,child:Text('${e['title']} • ${e['eventDate']}'))).toList(),
    onChanged:(v){if(v!=null)loadEventSetup(v);}
  ) else const Card(child:Padding(padding:EdgeInsets.all(10),child:Text('No event found. Create an event in the Events tab, enter both team names, mark registered players YES and assign them to the two teams. Then tap refresh here.'))),
  if(selectedEventId!=null)...[
    const SizedBox(height:8),
    Text('Match teams',style:Theme.of(c).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),
    const Text('Choose one team to bat and the other to bowl.',style:TextStyle(fontSize:12)),
    Row(children:[
      Expanded(child:DropdownButtonFormField<String>(initialValue:battingTeamName,decoration:const InputDecoration(labelText:'Batting team'),items:{battingTeamName,bowlingTeamName}.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){if(v!=null)changeBattingTeam(v);})),
      const SizedBox(width:8),
      Expanded(child:DropdownButtonFormField<String>(initialValue:bowlingTeamName,decoration:const InputDecoration(labelText:'Bowling team'),items:{battingTeamName,bowlingTeamName}.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){if(v!=null)changeBowlingTeam(v);}))
    ])
  ] else Row(children:[Expanded(child:TextField(controller:batCtl,decoration:const InputDecoration(labelText:'Batting team'))),const SizedBox(width:8),Expanded(child:TextField(controller:bowlCtl,decoration:const InputDecoration(labelText:'Bowling team')))]),
  Row(children:[const Text('Overs'),const SizedBox(width:12),DropdownButton<int>(value:overs,items:[5,6,7,8,9,10].map((v)=>DropdownMenuItem(value:v,child:Text('$v'))).toList(),onChanged:(v)=>setState(()=>overs=v ?? overs)),const Spacer(),Text('Over $overText / $overs',style:const TextStyle(fontWeight:FontWeight.bold))]),
  if(battingTeamPlayers.isNotEmpty||bowlingTeamPlayers.isNotEmpty)...[
    Text('Players on the field',style:Theme.of(c).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),
    DropdownButtonFormField<String>(
     key:ValueKey('opening-striker-$openingStriker-${balls.length}'),
     initialValue:battingTeamPlayers.contains(openingStriker)?openingStriker:null,
     isExpanded:true,
     decoration:InputDecoration(labelText:'Striker',isDense:true,filled:true,fillColor:const Color(0xff132b40),contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:11),border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Color(0xff31516a))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Color(0xff31516a)))),
     items:battingTeamPlayers.map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),
     onChanged:balls.isNotEmpty?null:(v){if(v!=null)setState(() { openingStriker=v; striker=v; });}),
    DropdownButtonFormField<String>(
     key:ValueKey('opening-nonstriker-$openingNon-${balls.length}'),
     initialValue:battingTeamPlayers.contains(openingNon)?openingNon:null,
     isExpanded:true,
     decoration:InputDecoration(labelText:'Non-striker',isDense:true,filled:true,fillColor:const Color(0xff132b40),contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:11),border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Color(0xff31516a))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Color(0xff31516a)))),
     items:battingTeamPlayers.where((v)=>v!=openingStriker).map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),
     onChanged:balls.isNotEmpty?null:(v){if(v!=null)setState(() { openingNon=v; non=v; });}),
    DropdownButtonFormField<String>(
     key:ValueKey('field-bowler-$bowler-${balls.length}'),
     initialValue:bowlingTeamPlayers.contains(bowler)?bowler:null,
     isExpanded:true,
     decoration:InputDecoration(labelText:'Current bowler',isDense:true,filled:true,fillColor:const Color(0xff132b40),contentPadding:const EdgeInsets.symmetric(horizontal:13,vertical:11),border:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Color(0xff31516a))),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(15),borderSide:const BorderSide(color:Color(0xff31516a)))),
     items:bowlingTeamPlayers.map((v)=>DropdownMenuItem(value:v,child:Text(v,overflow:TextOverflow.ellipsis))).toList(),
     onChanged:(v){if(v!=null)setState(()=>bowler=v);})
  ] else const Padding(padding:EdgeInsets.symmetric(vertical:8),child:Text('Assign YES voters to both event teams to load the player selectors.')),
  Container(
   padding:const EdgeInsets.all(17),
   decoration:BoxDecoration(
     gradient:const LinearGradient(colors:[Color(0xff172e46),Color(0xff10253a),Color(0xff0b1b2b)],begin:Alignment.topLeft,end:Alignment.bottomRight),
     borderRadius:BorderRadius.circular(24),
     border:Border.all(color:const Color(0xff38536d),width:1.1),
     boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.18),blurRadius:20,offset:const Offset(0,8))],
    ),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[const Icon(Icons.circle,color:Color(0xffff5268),size:9),const SizedBox(width:6),const Text('LIVE MATCH CENTRE',style:TextStyle(color:Colors.white70,fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2)),const Spacer(),Text('$overText / $overs OV',style:const TextStyle(color:Color(0xffa4f4d9),fontWeight:FontWeight.w900))]),
    const SizedBox(height:10),
    Row(children:[
     _teamLogo(batCtl.text,const Color(0xff6e91ff),size:42),
     const SizedBox(width:10),
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(batCtl.text,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16),maxLines:1,overflow:TextOverflow.ellipsis),
      Text('BATTING  •  $overText OVERS',style:const TextStyle(color:Color(0xffa9bdd4),fontSize:9,fontWeight:FontWeight.w800,letterSpacing:.7)),
     ])),
     Text('$runs/$wickets',style:const TextStyle(color:Colors.white,fontSize:39,fontWeight:FontWeight.w900,letterSpacing:-1.4)),
    ]),
    Row(children:[
     _teamLogo(bowlCtl.text,const Color(0xffb17aff),size:25),
     const SizedBox(width:7),
     Expanded(child:Text('BOWLING  •  ${bowlCtl.text}',style:const TextStyle(color:Color(0xffb7c8dc),fontSize:10,fontWeight:FontWeight.w800),maxLines:1,overflow:TextOverflow.ellipsis)),
     Text('Extras $extras',style:const TextStyle(color:Colors.white70,fontSize:10,fontWeight:FontWeight.w700)),
    ]),
    const SizedBox(height:13),
    Row(children:[_batterScorecard(striker,onStrike:true),const SizedBox(width:8),_batterScorecard(non,onStrike:false)]),
    const SizedBox(height:12),
    _bowlerCard(),
   ]),
  ),
  const SizedBox(height:14),
  Text('Batting scorecard',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
  Container(
   padding:const EdgeInsets.all(12),
   decoration:BoxDecoration(
    gradient:const LinearGradient(colors:[Color(0xff152b41),Color(0xff0e2032)],begin:Alignment.topLeft,end:Alignment.bottomRight),
    borderRadius:BorderRadius.circular(20),
    border:Border.all(color:const Color(0xff3a5878)),
   ),
   child:Column(children:[
   Row(children:[const Expanded(flex:3,child:Text('BATTER',style:TextStyle(color:Color(0xff9fb2c6),fontSize:9,fontWeight:FontWeight.w900,letterSpacing:.8))),for(final h in ['R','B','4s','6s','SR'])Expanded(child:Text(h,textAlign:TextAlign.end,style:const TextStyle(color:Color(0xff9fb2c6),fontSize:9,fontWeight:FontWeight.w900)))]),
   const Divider(color:Color(0xff30485f)),
   ...battingTeamPlayers.map((name){
    final f=_battingFigures(name);final isOut=dismissedBatters.contains(name);final atCrease=name==striker||name==non;
    return Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Row(children:[
     Expanded(flex:3,child:Row(children:[_playerAvatar(name,size:27),const SizedBox(width:5),Expanded(child:Text('$name${isOut?' • OUT':atCrease?' • NOT OUT':''}',style:TextStyle(color:isOut?const Color(0xffff8294):const Color(0xffe3ebf4),fontSize:10,fontWeight:FontWeight.w700),maxLines:1,overflow:TextOverflow.ellipsis))])),
     Expanded(child:Text('${f['runs']}',textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w800))),
     Expanded(child:Text('${f['balls']}',textAlign:TextAlign.end)),
     Expanded(child:Text('${f['4s']}',textAlign:TextAlign.end)),
     Expanded(child:Text('${f['6s']}',textAlign:TextAlign.end)),
     Expanded(child:Text((f['sr'] as double).toStringAsFixed(1),textAlign:TextAlign.end)),
    ]));
   }),
  ])),
  overTracker(c),
  const SizedBox(height:10),
  Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
   Text('SCORING',style:Theme.of(c).textTheme.titleSmall?.copyWith(fontWeight:FontWeight.w900,letterSpacing:1.1)),
   Text('Tap a run',style:Theme.of(c).textTheme.bodySmall?.copyWith(color:Colors.white60)),
  ]),
  const SizedBox(height:9),
  Wrap(alignment:WrapAlignment.spaceBetween,spacing:7,runSpacing:9,children:[
   _roundScoreControl('0','DOT',()=>add('0','run',0,0,1,0),accent:const Color(0xff91a5b7),diameter:48),
   _roundScoreControl('1','RUN',()=>add('1','run',1,0,1,0),accent:const Color(0xff91a5b7),diameter:48),
   _roundScoreControl('2','RUNS',()=>add('2','run',2,0,1,0),accent:const Color(0xff91a5b7),diameter:48),
   _roundScoreControl('3','RUNS',()=>add('3','run',3,0,1,0),accent:const Color(0xff91a5b7),diameter:48),
   _roundScoreControl('4','FOUR',()=>add('4','run',4,0,1,0),accent:const Color(0xff19e69a),diameter:48),
   _roundScoreControl('6','SIX',()=>add('6','run',6,0,1,0),accent:const Color(0xffb52cff),diameter:48),
  ]),
  const SizedBox(height:13),
  Text('EXTRAS & WICKET',style:Theme.of(c).textTheme.titleSmall?.copyWith(fontWeight:FontWeight.w900,letterSpacing:1.0)),
  const SizedBox(height:8),
  Wrap(alignment:WrapAlignment.start,spacing:7,runSpacing:8,children:[
   _extraScoreControl('WD','+1',()=>add('Wd','wide',0,1,0,0),accent:const Color(0xffffad32)),
   _extraScoreControl('NB','0',()=>add('Nb','no-ball',0,0,0,0),accent:const Color(0xff398dff)),
   _extraScoreControl('B','+1',()=>add('B','bye',0,1,1,0)),
   _extraScoreControl('LB','+1',()=>add('Lb','leg-bye',0,1,1,0)),
   _extraScoreControl('W','OUT',wicketDialog,accent:const Color(0xffff365d),wicket:true),
   _extraScoreControl('PEN','+5',()=>add('P','penalty',0,5,0,0),accent:const Color(0xffa66bff)),
  ]),
  Row(children:[Expanded(child:OutlinedButton.icon(onPressed:undo,icon:const Icon(Icons.undo),label:const Text('Undo ball'))),const SizedBox(width:8),Expanded(child:FilledButton.icon(onPressed:save,icon:const Icon(Icons.save),label:const Text('Save match')))]),
  const SizedBox(height:8),Text('Recording and DRS',style:Theme.of(c).textTheme.titleMedium),
  Row(children:[Expanded(child:OutlinedButton.icon(onPressed:record,icon:const Icon(Icons.videocam),label:const Text('Record clip'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:replay,icon:const Icon(Icons.slow_motion_video),label:const Text('Slow replay')))]),
  SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:drsReview,icon:const Icon(Icons.gavel),label:const Text('Manual DRS review'))),
  if(videoPath!=null)Text('Recorded clip: ${p.basename(videoPath!)}',style:Theme.of(c).textTheme.bodySmall),
  if(drsReviews.isNotEmpty)...[
    Text('DRS review history',style:Theme.of(c).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),
    ...drsReviews.map((r)=>ListTile(dense:true,leading:const Icon(Icons.fact_check_outlined),title:Text(r)))
  ],
  const SizedBox(height:8),Text('Ball-by-ball timeline',style:Theme.of(c).textTheme.titleMedium),
  ...balls.asMap().entries.toList().reversed.take(18).map((entry)=>Container(
   margin:const EdgeInsets.only(bottom:6),
   padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
   decoration:BoxDecoration(color:const Color(0xff14283b),borderRadius:BorderRadius.circular(13),border:Border.all(color:const Color(0xff2e465e))),
   child:Row(children:[
    Container(width:29,height:29,decoration:BoxDecoration(shape:BoxShape.circle,color:const Color(0xff203a52),border:Border.all(color:const Color(0xff71869a))),alignment:Alignment.center,child:Text('${entry.key+1}',style:const TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.w900))),
    const SizedBox(width:9),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text('${entry.value.label} • ${entry.value.kind}',style:const TextStyle(color:Color(0xffe4edf6),fontSize:11,fontWeight:FontWeight.w800)),
     Text('${entry.value.commentary}  •  Bat ${entry.value.bat}, extras ${entry.value.extra}',style:const TextStyle(color:Color(0xff9fb2c6),fontSize:9),maxLines:2,overflow:TextOverflow.ellipsis),
    ])),
    IconButton(tooltip:'Edit delivery',icon:const Icon(Icons.edit,size:16,color:Color(0xffa9bdd4)),onPressed:()=>editDelivery(entry.key)),
   ]),
  ))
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
double speed=1.0;
@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Slow-motion video replay')),body:ctl==null||!ctl!.value.isInitialized?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(12),children:[
 AspectRatio(aspectRatio:ctl!.value.aspectRatio,child:VideoPlayer(ctl!)),
 VideoProgressIndicator(ctl!,allowScrubbing:true,padding:const EdgeInsets.symmetric(vertical:16)),
 Row(mainAxisAlignment:MainAxisAlignment.center,children:[IconButton(icon:Icon(ctl!.value.isPlaying?Icons.pause_circle_filled:Icons.play_circle_fill,size:42),onPressed:(){setState(()=>ctl!.value.isPlaying?ctl!.pause():ctl!.play());})]),
 const SizedBox(height:8),const Text('Playback speed',textAlign:TextAlign.center,style:TextStyle(fontWeight:FontWeight.bold)),
 Wrap(alignment:WrapAlignment.center,spacing:8,children:[0.25,0.5,0.75,1.0].map((v)=>ChoiceChip(label:Text('$v×'),selected:speed==v,onSelected:(_){setState(()=>speed=v);ctl!.setPlaybackSpeed(v);if(!ctl!.value.isPlaying)ctl!.play();})).toList()),
 const SizedBox(height:8),const Text('Slow playback does not create extra frames that were not captured by the camera.',textAlign:TextAlign.center)
 ]));}

class AiCricketPage extends StatefulWidget {
  const AiCricketPage({super.key});
  @override State<AiCricketPage> createState() => _AiCricketPageState();
}

class _AiCricketPageState extends State<AiCricketPage> {
  List<Map<String,Object?>> matches = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final rows = await LocalStore.matches();
    if (mounted) setState(() { matches = rows; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final latest = matches.isEmpty ? null : matches.first;
    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff173e6a), Color(0xff102b4c), Color(0xff0a1b31)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.auto_awesome, color: Color(0xffc18aff)),
                  SizedBox(width: 8),
                  Text('CRICKETPRO INTELLIGENCE', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                ]),
                SizedBox(height: 12),
                Text('Your AI Cricket Coach', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900)),
                SizedBox(height: 7),
                Text('Understand match momentum, player form and key moments from your scorecard.', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Intelligence tools', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.insights)),
            title: const Text('Match momentum'),
            subtitle: const Text('Review scoring rate, wickets and over-by-over progress.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showInsight(context, 'Match momentum', latest == null
              ? 'Save a match scorecard to generate a momentum summary.'
              : 'Latest saved match: ${latest['batting']} scored ${latest['runs']}/${latest['wickets']} in ${latest['deliveryCount'] ?? 0} recorded deliveries. This is a scorecard summary, not a trained prediction.'),
          )),
          Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.groups_2_outlined)),
            title: const Text('Player performance'),
            subtitle: const Text('Review player participation and saved match results.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showInsight(context, 'Player performance', 'Player-level analytics will be available when player scorecards are linked to saved matches.'),
          )),
          Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.record_voice_over_outlined)),
            title: const Text('Smart commentary'),
            subtitle: const Text('Generate context-aware commentary from each delivery.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showInsight(context, 'Smart commentary', 'Ball-by-ball commentary is currently generated from scoring events. Connecting a cloud AI model will enable richer contextual commentary.'),
          )),
          Card(child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.query_stats)),
            title: const Text('Win probability'),
            subtitle: const Text('A future calibrated forecast using match state and player data.'),
            trailing: const Icon(Icons.lock_outline),
            onTap: () => _showInsight(context, 'Win probability', 'A reliable win-probability model needs historical match data and model calibration. No prediction is being fabricated in this offline build.'),
          )),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Offline AI preview: these tools currently provide scorecard-based summaries and feature previews. A real generative AI coach and trained prediction service require a configured cloud AI API.'),
            ),
          ),
        ],
      ),
    );
  }

  void _showInsight(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ),
    );
  }
}

class HistoryPage extends StatefulWidget{const HistoryPage({super.key});@override State<HistoryPage> createState()=>_HistoryPageState();}
class _HistoryPageState extends State<HistoryPage>{
 List<Map<String,Object?>> rows=[];
 @override void initState(){super.initState();load();}
 Future<void> load()async{rows=await LocalStore.matches();if(mounted)setState((){});}
 @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(12),children:[
  Text('Match history',style:Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900)),
  const Text('Open any saved match to view its full batting and bowling summary.'),
  const SizedBox(height:10),
  if(rows.isEmpty)const Text('No saved matches yet.'),
  ...rows.map((m)=>Card(child:ListTile(
   leading:const CircleAvatar(child:Icon(Icons.sports_cricket)),
   title:Text((m['title']??'Cricket match').toString(),style:const TextStyle(fontWeight:FontWeight.w800)),
   subtitle:Text('${m['runs']}/${m['wickets']}  •  ${m['deliveryCount']} legal balls\n${m['created']}'),
   isThreeLine:true,
   trailing:const Icon(Icons.chevron_right),
   onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>MatchSummaryPage(match:m))),
  ))),
 ]);
}

class MatchSummaryPage extends StatelessWidget {
 final Map<String,Object?> match;
 const MatchSummaryPage({super.key,required this.match});

 List<Map<String,dynamic>> get deliveries {
  try {
   final raw=jsonDecode((match['balls']??'[]').toString()) as List;
   return raw.map((e)=>Map<String,dynamic>.from(e as Map)).toList();
  } catch (_) { return []; }
 }

 List<String> _names(String key,String fallback){
  try {
   final raw=jsonDecode((match[key]??'[]').toString()) as List;
   return raw.map((e)=>e.toString()).where((e)=>e.trim().isNotEmpty).toList();
  } catch (_) { return fallback.isEmpty?[]:[fallback]; }
 }

 Map<String,int> _bat(String player) {
  int runs=0,balls=0,dots=0,ones=0,twos=0,threes=0,fours=0,sixes=0;
  for(final d in deliveries){
   if(d['batterName']!=player)continue;
   final kind=(d['kind']??'').toString();
   final bat=(d['bat'] as num?)?.toInt()??0;
   if(kind!='wide')balls++;
   runs+=bat;
   if(kind=='run'&&bat==0)dots++;
   if(bat==1)ones++; if(bat==2)twos++; if(bat==3)threes++; if(bat==4)fours++; if(bat==6)sixes++;
  }
  return {'runs':runs,'balls':balls,'dots':dots,'1s':ones,'2s':twos,'3s':threes,'4s':fours,'6s':sixes};
 }

 Map<String,int> _bowl(String player) {
  int balls=0,runs=0,wickets=0,dots=0,ones=0,twos=0,threes=0,fours=0,sixes=0,wides=0,noBalls=0;
  for(final d in deliveries){
   if(d['bowlerName']!=player)continue;
   final kind=(d['kind']??'').toString();
   final bat=(d['bat'] as num?)?.toInt()??0;
   final extra=(d['extra'] as num?)?.toInt()??0;
   balls+=(d['legal'] as num?)?.toInt()??0;
   if(kind=='wide'){wides+=extra;runs+=extra;}
   else if(kind=='no-ball'){noBalls++;runs+=bat+extra;}
   else if(kind!='bye'&&kind!='leg-bye'){runs+=bat+extra;}
   if((d['wicket'] as num?)?.toInt()==1&&d['wicketType']!='Run out'&&d['wicketType']!='Retired hurt')wickets++;
   if(kind=='run'&&bat==0)dots++;
   if(bat==1)ones++;if(bat==2)twos++;if(bat==3)threes++;if(bat==4)fours++;if(bat==6)sixes++;
  }
  return {'balls':balls,'runs':runs,'wickets':wickets,'dots':dots,'1s':ones,'2s':twos,'3s':threes,'4s':fours,'6s':sixes,'wides':wides,'noBalls':noBalls};
 }

 @override Widget build(BuildContext c) {
  final batting=(match['batting']??'Batting team').toString();
  final bowling=(match['bowling']??'Bowling team').toString();
  final total=(match['runs'] as num?)?.toInt()??0;
  final wkts=(match['wickets'] as num?)?.toInt()??0;
  final legal=(match['deliveryCount'] as num?)?.toInt()??0;
  final extras=deliveries.fold<int>(0,(a,d)=>a+((d['extra'] as num?)?.toInt()??0));
  final batters=_names('battingPlayers',batting);
  final bowlers=_names('bowlingPlayers',bowling);
  final actualBowlers=({...bowlers,...deliveries.map((d)=>(d['bowlerName']??'').toString()).where((n)=>n.isNotEmpty)}).toList();
  final actualBatters=({...batters,...deliveries.map((d)=>(d['batterName']??'').toString()).where((n)=>n.isNotEmpty)}).toList();
  final overs=(match['overs'] as num?)?.toInt()??0;
  final overText='${legal~/6}.${legal%6}';
  final runRate=legal==0?0.0:total*6/legal;
  return Scaffold(
   appBar:AppBar(title:const Text('Complete match summary')),
   body:ListView(padding:const EdgeInsets.all(14),children:[
    Container(
     padding:const EdgeInsets.all(20),
     decoration:BoxDecoration(
       gradient:const LinearGradient(colors:[Color(0xff173e6a),Color(0xff102b4c),Color(0xff0a1b31)],begin:Alignment.topLeft,end:Alignment.bottomRight),
       borderRadius:BorderRadius.circular(22),
       border:Border.all(color:const Color(0xff3b79b5),width:1.2),
       boxShadow:[BoxShadow(color:const Color(0xff1685e8).withValues(alpha:.12),blurRadius:18,offset:const Offset(0,7))],
      ),
     child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('INNINGS SUMMARY',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.w900,letterSpacing:1.2)),
      const SizedBox(height:10),
      Text(batting,style:const TextStyle(color:Colors.white,fontSize:18,fontWeight:FontWeight.w900)),
      Text('$total/$wkts',style:const TextStyle(color:Colors.white,fontSize:48,fontWeight:FontWeight.w900)),
      Text('$overText overs  •  ${overs==0?'Overs not set':'$overs overs'}  •  Run rate ${runRate.toStringAsFixed(2)}',style:const TextStyle(color:Colors.white70)),
      const SizedBox(height:12),
      Row(children:[
       _summaryMetric('EXTRAS','$extras'),
       _summaryMetric('LEGAL BALLS','$legal'),
       _summaryMetric('WICKETS','$wkts'),
      ]),
      const SizedBox(height:14),
      Text('Bowling team: $bowling',style:const TextStyle(color:Color(0xffb6d9ff),fontWeight:FontWeight.w700)),
     ]),
    ),
    const SizedBox(height:16),
    Text('$batting – batting scorecard',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    Card(child:Padding(padding:const EdgeInsets.all(10),child:Column(children:[
     const Row(children:[Expanded(flex:3,child:Text('BATTER',style:TextStyle(fontWeight:FontWeight.w900,fontSize:10))),Expanded(child:Text('R',textAlign:TextAlign.end)),Expanded(child:Text('B',textAlign:TextAlign.end)),Expanded(child:Text('4s',textAlign:TextAlign.end)),Expanded(child:Text('6s',textAlign:TextAlign.end)),Expanded(child:Text('SR',textAlign:TextAlign.end))]),
     const Divider(),
     ...actualBatters.map((name){
      final f=_bat(name);final ballsFaced=f['balls']!;final sr=ballsFaced==0?0.0:f['runs']!*100/ballsFaced;
      final dismissal=deliveries.where((d)=>d['dismissedBatter']==name).toList();
      final out=dismissal.isNotEmpty;
      final how=out?' • ${(dismissal.last['wicketType']??'Out')}':' • Not out';
      return Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(children:[
       Expanded(flex:3,child:Text('$name$how',style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700),maxLines:2,overflow:TextOverflow.ellipsis)),
       Expanded(child:Text('${f['runs']}',textAlign:TextAlign.end,style:const TextStyle(fontWeight:FontWeight.w900))),
       Expanded(child:Text('${f['balls']}',textAlign:TextAlign.end)),
       Expanded(child:Text('${f['4s']}',textAlign:TextAlign.end)),
       Expanded(child:Text('${f['6s']}',textAlign:TextAlign.end)),
       Expanded(child:Text(sr.toStringAsFixed(1),textAlign:TextAlign.end)),
      ]));
     }),
    ]))),
    const SizedBox(height:12),
    Text('$bowling – bowling figures',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    Card(child:Padding(padding:const EdgeInsets.all(10),child:Column(children:[
     const Row(children:[Expanded(flex:3,child:Text('BOWLER',style:TextStyle(fontWeight:FontWeight.w900,fontSize:10))),Expanded(child:Text('O',textAlign:TextAlign.end)),Expanded(child:Text('R',textAlign:TextAlign.end)),Expanded(child:Text('W',textAlign:TextAlign.end)),Expanded(child:Text('Econ',textAlign:TextAlign.end))]),
     const Divider(),
     ...actualBowlers.map((name){
      final f=_bowl(name);final b=f['balls']!;final econ=b==0?0.0:f['runs']!*6/b;
      return Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(children:[
       Expanded(flex:3,child:Text(name,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700))),
       Expanded(child:Text('${b~/6}.${b%6}',textAlign:TextAlign.end)),
       Expanded(child:Text('${f['runs']}',textAlign:TextAlign.end)),
       Expanded(child:Text('${f['wickets']}',textAlign:TextAlign.end)),
       Expanded(child:Text(econ.toStringAsFixed(2),textAlign:TextAlign.end)),
      ]));
     }),
    ]))),
    const SizedBox(height:12),
    Text('Bowler performance',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    ...actualBowlers.map((name){final f=_bowl(name);final b=f['balls']!;final econ=b==0?0.0:f['runs']!*6/b;return Container(margin:const EdgeInsets.only(top:8),padding:const EdgeInsets.all(13),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xff142e4b),Color(0xff0b1c31)]),borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xff287bb4))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Row(children:[Container(width:39,height:39,decoration:BoxDecoration(shape:BoxShape.circle,color:const Color(0xff174e78),border:Border.all(color:const Color(0xff59d7ff))),child:const Icon(Icons.sports_baseball,color:Color(0xff8ce8ff))),const SizedBox(width:10),Expanded(child:Text(name,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:14))),Text('${f['wickets']}/${f['runs']}',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Color(0xff72e4ff)))]),
     const SizedBox(height:11),Row(children:[_summaryMetric('OVERS','${b~/6}.${b%6}'),_summaryMetric('MAIDENS','—'),_summaryMetric('ECON',econ.toStringAsFixed(2)),_summaryMetric('DOTS','${f['dots']}')]),
     const Divider(height:20),Wrap(spacing:6,runSpacing:6,children:[for(final item in ['1s ${f['1s']}','2s ${f['2s']}','3s ${f['3s']}','4s ${f['4s']}','6s ${f['6s']}','WD ${f['wides']}','NB ${f['noBalls']}'])Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:6),decoration:BoxDecoration(color:const Color(0xff1a3b5b),borderRadius:BorderRadius.circular(9),border:Border.all(color:const Color(0xff315e82))),child:Text(item,style:const TextStyle(color:Color(0xffc5e9fa),fontSize:10,fontWeight:FontWeight.w800)))])
    ]));}),
    const SizedBox(height:12),
    Text('Fall of wickets',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     if(deliveries.where((d)=>(d['wicket'] as num?)?.toInt()==1).isEmpty)const Text('No wickets recorded.'),
     ...deliveries.where((d)=>(d['wicket'] as num?)?.toInt()==1).map((d)=>Text('${deliveries.indexOf(d)+1}. ${d['dismissedBatter']??'Batter'} – ${d['wicketType']??'Wicket'} • Bowler ${d['bowlerName']??'Not recorded'} • Incoming ${d['incomingBatter']??'Not recorded'}')),
    ]))),
    const SizedBox(height:12),
    Text('Over-by-over summary',style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w900)),
    ..._overSummary().map((o)=>Card(child:ListTile(title:Text('Over ${o['over']}'),trailing:Text('${o['runs']} runs'),subtitle:Text('${o['legal']} legal balls • ${o['wickets']} wickets')))),
   ]),
  );
 }

 Widget _summaryMetric(String label,String value)=>Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(value,style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w900)),Text(label,style:const TextStyle(color:Colors.white70,fontSize:9,fontWeight:FontWeight.w800))]));

 List<Map<String,int>> _overSummary(){
  final out=<Map<String,int>>[];int over=1,runs=0,legal=0,wkts=0;
  for(final d in deliveries){
   runs+=(d['bat'] as num?)?.toInt()??0;runs+=(d['extra'] as num?)?.toInt()??0;
   legal+=(d['legal'] as num?)?.toInt()??0;wkts+=(d['wicket'] as num?)?.toInt()??0;
   if(legal==6){out.add({'over':over++,'runs':runs,'legal':legal,'wickets':wkts});runs=0;legal=0;wkts=0;}
  }
  if(legal>0||runs>0)out.add({'over':over,'runs':runs,'legal':legal,'wickets':wkts});
  return out;
 }
}
