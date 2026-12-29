import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _cyan = Color(0xff59d7ff);
const _panel = Color(0xff10223a);

SupabaseClient get _db => Supabase.instance.client;
String get _uid => _db.auth.currentUser!.id;

class WebTeamsPage extends StatefulWidget {
  const WebTeamsPage({super.key});
  @override
  State<WebTeamsPage> createState() => _WebTeamsPageState();
}
class _WebTeamsPageState extends State<WebTeamsPage> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _message;
  Future<List<Map<String, dynamic>>> _load() async =>
      List<Map<String, dynamic>>.from(await _db.from('teams').select().order('created_at', ascending: false));
  Future<void> _create() async {
    if (_name.text.trim().isEmpty) return;
    setState(() { _busy = true; _message = null; });
    try {
      await _db.from('teams').insert({'owner_id': _uid, 'name': _name.text.trim()});
      _name.clear();
      setState(() => _message = 'Team created.');
    } catch (e) { setState(() => _message = 'Could not create team: $e'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  void dispose() { _name.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => _Workspace(
    title: 'Teams & players', subtitle: 'Create teams and view teams available to your account.',
    action: Row(children: [
      Expanded(child: TextField(controller: _name, decoration: const InputDecoration(labelText: 'New team name'))),
      const SizedBox(width: 10),
      FilledButton(onPressed: _busy ? null : _create, child: const Text('Create')),
    ]),
    message: _message,
    child: FutureBuilder<List<Map<String, dynamic>>>(
      future: _load(), builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Text('Unable to load teams: ${snap.error}');
        final rows = snap.data ?? [];
        if (rows.isEmpty) return const Text('No teams yet. Create your first team above.');
        return Column(children: rows.map((t) => ListTile(
          leading: const CircleAvatar(child: Icon(Icons.groups_rounded)),
          title: Text(t['name']?.toString() ?? 'Team'),
          subtitle: Text('Created ${t['created_at'] ?? ''}'),
        )).toList());
      }),
  );
}

class WebEventsPage extends StatefulWidget {
  const WebEventsPage({super.key});
  @override
  State<WebEventsPage> createState() => _WebEventsPageState();
}
class _WebEventsPageState extends State<WebEventsPage> {
  final _name = TextEditingController();
  final _ground = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  bool _busy = false;
  String? _message;
  Future<List<Map<String, dynamic>>> _load() async =>
      List<Map<String, dynamic>>.from(await _db.from('events').select().order('starts_at'));
  Future<void> _create() async {
    if (_name.text.trim().isEmpty) return;
    setState(() { _busy = true; _message = null; });
    try {
      await _db.from('events').insert({
        'organizer_id': _uid, 'name': _name.text.trim(),
        'ground': _ground.text.trim().isEmpty ? null : _ground.text.trim(),
        'starts_at': _date.toUtc().toIso8601String(), 'voting_open': true,
      });
      _name.clear(); _ground.clear();
      setState(() => _message = 'Event created. Players can now submit availability.');
    } catch (e) { setState(() => _message = 'Could not create event: $e'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _vote(String eventId, String vote) async {
    try {
      await _db.from('event_votes').upsert({
        'event_id': eventId, 'user_id': _uid, 'response': vote,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      setState(() => _message = 'Your response was saved.');
    } catch (e) { setState(() => _message = 'Voting is unavailable: $e'); }
  }
  @override
  void dispose() { _name.dispose(); _ground.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => _Workspace(
    title: 'Events', subtitle: 'Organise a cricket day and collect player availability.',
    action: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(controller: _name, decoration: const InputDecoration(labelText: 'Event name')),
      const SizedBox(height: 10),
      TextField(controller: _ground, decoration: const InputDecoration(labelText: 'Ground (optional)')),
      const SizedBox(height: 10),
      OutlinedButton.icon(onPressed: () async {
        final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 730)));
        if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute));
        if (!mounted) return;
        final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
        if (t != null) setState(() => _date = DateTime(_date.year, _date.month, _date.day, t.hour, t.minute));
      }, icon: const Icon(Icons.calendar_month), label: Text('Date & time: ${_date.toLocal()}')),
      const SizedBox(height: 10),
      FilledButton(onPressed: _busy ? null : _create, child: Text(_busy ? 'Creating…' : 'Create event')),
    ]),
    message: _message,
    child: FutureBuilder<List<Map<String, dynamic>>>(
      future: _load(), builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Text('Unable to load events: ${snap.error}');
        final rows = snap.data ?? [];
        if (rows.isEmpty) return const Text('No events found.');
        return Column(children: rows.map((e) => Card(child: Padding(
          padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e['name']?.toString() ?? 'Event', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
            Text('${e['ground'] ?? 'Ground not set'} • ${e['starts_at'] ?? ''}'),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              OutlinedButton(onPressed: e['voting_open'] == true ? () => _vote(e['id'].toString(), 'yes') : null, child: const Text('YES')),
              OutlinedButton(onPressed: e['voting_open'] == true ? () => _vote(e['id'].toString(), 'no') : null, child: const Text('NO')),
            ]),
          ]),
        ))).toList());
      }),
  );
}

class WebMatchesPage extends StatefulWidget {
  const WebMatchesPage({super.key});
  @override
  State<WebMatchesPage> createState() => _WebMatchesPageState();
}
class _WebMatchesPageState extends State<WebMatchesPage> {
  final _title = TextEditingController();
  final _code = TextEditingController();
  final _overs = TextEditingController(text: '7');
  bool _busy = false;
  String? _message;
  Future<List<Map<String, dynamic>>> _load() async =>
      List<Map<String, dynamic>>.from(await _db.from('matches').select().order('created_at', ascending: false));
  Future<void> _create() async {
    final overs = int.tryParse(_overs.text) ?? 7;
    if (_title.text.trim().isEmpty || overs < 1 || overs > 100) {
      setState(() => _message = 'Enter a match title and overs between 1 and 100.'); return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      final row = await _db.from('matches').insert({
        'created_by': _uid, 'title': _title.text.trim(), 'overs_limit': overs,
      }).select().single();
      await _db.from('match_devices').insert({
        'match_id': row['id'], 'user_id': _uid, 'device_role': 'umpire',
        'device_name': 'Web umpire', 'is_connected': true, 'last_seen_at': DateTime.now().toUtc().toIso8601String(),
      });
      _title.clear();
      setState(() => _message = 'Match created. Share join code: ${row['join_code']}');
    } catch (e) { setState(() => _message = 'Could not create match: $e'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  Future<void> _join(String role) async {
    if (_code.text.trim().isEmpty) return;
    setState(() { _busy = true; _message = null; });
    try {
      await _db.rpc('join_match_by_code', params: {
        'p_join_code': _code.text.trim(), 'p_device_role': role, 'p_device_name': 'CricketPro web',
      });
      setState(() => _message = 'Joined match as ${role.replaceAll('_', ' ')}.');
    } catch (e) { setState(() => _message = 'Could not join match: $e'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  void dispose() { _title.dispose(); _code.dispose(); _overs.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => _Workspace(
    title: 'Match centre', subtitle: 'Create matches, invite connected devices and view match status.',
    action: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(controller: _title, decoration: const InputDecoration(labelText: 'Match title')),
      const SizedBox(height: 9),
      TextField(controller: _overs, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Overs (1–100)')),
      const SizedBox(height: 9),
      FilledButton(onPressed: _busy ? null : _create, child: const Text('Create match')),
      const Divider(height: 28),
      TextField(controller: _code, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: 'Match join code')),
      const SizedBox(height: 9),
      Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton(onPressed: _busy ? null : () => _join('viewer'), child: const Text('Join as viewer')),
        OutlinedButton(onPressed: _busy ? null : () => _join('bowler_camera'), child: const Text('Join bowler camera')),
        OutlinedButton(onPressed: _busy ? null : () => _join('batting_camera'), child: const Text('Join batting camera')),
      ]),
    ]),
    message: _message,
    child: FutureBuilder<List<Map<String, dynamic>>>(
      future: _load(), builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Text('Unable to load matches: ${snap.error}');
        final rows = snap.data ?? [];
        if (rows.isEmpty) return const Text('No matches found.');
        return Column(children: rows.map((m) => Card(child: ListTile(
          leading: const Icon(Icons.sports_cricket, color: _cyan),
          title: Text(m['title']?.toString() ?? 'Match'),
          subtitle: Text('Code: ${m['join_code']} • ${m['overs_limit']} overs • ${m['status']}'),
        ))).toList());
      }),
  );
}

class _Workspace extends StatelessWidget {
  const _Workspace({required this.title, required this.subtitle, required this.action, required this.child, this.message});
  final String title, subtitle;
  final Widget action, child;
  final String? message;
  @override
  Widget build(BuildContext context) => Center(child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 850),
    child: ListView(padding: const EdgeInsets.all(22), children: [
      Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: Color(0xffa9bdca))),
      const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(18), child: action)),
      if (message != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(message!, style: const TextStyle(color: _cyan))),
      const SizedBox(height: 18),
      Text('Your workspace', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      child,
    ]),
  ));
}
