import 'package:material_ui/material_ui.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _cyan = Color(0xff59d7ff);

SupabaseClient get _db => Supabase.instance.client;
String get _uid => _db.auth.currentUser!.id;

class WebTeamsPage extends StatefulWidget {
  const WebTeamsPage({super.key});
  @override
  State<WebTeamsPage> createState() => _WebTeamsPageState();
}
class _WebTeamsPageState extends State<WebTeamsPage> {
  final _name = TextEditingController();
  bool _busy = false, _loading = true;
  String? _message, _selectedTeam, _selectedUser;
  String _role = 'player';
  List<Map<String, dynamic>> _teams = [], _profiles = [], _members = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final teams = await _db.from('teams').select().order('created_at', ascending: false);
      final profiles = await _db.from('profiles').select('id,first_name,last_name').order('first_name');
      if (!mounted) return;
      setState(() {
        _teams = List<Map<String, dynamic>>.from(teams);
        _profiles = List<Map<String, dynamic>>.from(profiles);
        _loading = false;
        if (_selectedTeam == null && _teams.isNotEmpty) _selectedTeam = _teams.first['id'].toString();
      });
      if (_selectedTeam != null) await _loadMembers();
    } catch (e) {
      if (mounted) setState(() { _loading = false; _message = 'Unable to load teams or player profiles: $e'; });
    }
  }

  Future<void> _loadMembers() async {
    if (_selectedTeam == null) return;
    try {
      final rows = await _db.from('team_members').select().eq('team_id', _selectedTeam!);
      if (mounted) setState(() => _members = List<Map<String, dynamic>>.from(rows));
    } catch (e) {
      if (mounted) setState(() => _message = 'Unable to load roster: $e');
    }
  }

  Future<void> _create() async {
    if (_name.text.trim().isEmpty) return;
    setState(() { _busy = true; _message = null; });
    try {
      final row = await _db.from('teams').insert({'owner_id': _uid, 'name': _name.text.trim()}).select().single();
      _name.clear();
      await _load();
      if (mounted) setState(() { _selectedTeam = row['id'].toString(); _message = 'Team created. Add players to its roster below.'; });
      await _loadMembers();
    } catch (e) {
      if (mounted) setState(() => _message = 'Could not create team: $e');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _addMember() async {
    if (_selectedTeam == null || _selectedUser == null) return;
    setState(() { _busy = true; _message = null; });
    try {
      await _db.from('team_members').upsert({
        'team_id': _selectedTeam, 'user_id': _selectedUser, 'member_role': _role,
      });
      await _loadMembers();
      if (mounted) setState(() => _message = 'Player added to team roster.');
    } catch (e) {
      if (mounted) setState(() => _message = 'Could not add player. Only the team owner can manage this roster. $e');
    } finally { if (mounted) setState(() => _busy = false); }
  }

  String _profileName(String id) {
    final p = _profiles.where((x) => x['id'].toString() == id);
    if (p.isEmpty) return 'Player profile';
    return '${p.first['first_name'] ?? ''} ${p.first['last_name'] ?? ''}'.trim();
  }

  @override
  void dispose() { _name.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => _Workspace(
    title: 'Teams & players',
    subtitle: 'Create teams, add registered player profiles and manage team rosters.',
    action: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(controller: _name, decoration: const InputDecoration(labelText: 'New team name')),
      const SizedBox(height: 10),
      FilledButton(onPressed: _busy ? null : _create, child: const Text('Create team')),
      if (_teams.isNotEmpty) ...[
        const Divider(height: 28),
        DropdownButtonFormField<String>(
          initialValue: _teams.any((t) => t['id'].toString() == _selectedTeam) ? _selectedTeam : null,
          decoration: const InputDecoration(labelText: 'Select team'),
          items: _teams.map((t) => DropdownMenuItem<String>(
            value: t['id'].toString(), child: Text(t['name'].toString()),
          )).toList(),
          onChanged: (v) async { setState(() => _selectedTeam = v); await _loadMembers(); },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _profiles.any((p) => p['id'].toString() == _selectedUser) ? _selectedUser : null,
          decoration: const InputDecoration(labelText: 'Registered player profile'),
          items: _profiles.map((p) => DropdownMenuItem<String>(
            value: p['id'].toString(),
            child: Text('${p['first_name'] ?? ''} ${p['last_name'] ?? ''}'.trim()),
          )).toList(),
          onChanged: (v) => setState(() => _selectedUser = v),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _role,
          decoration: const InputDecoration(labelText: 'Team role'),
          items: const [
            DropdownMenuItem(value: 'player', child: Text('Player')),
            DropdownMenuItem(value: 'captain', child: Text('Captain')),
            DropdownMenuItem(value: 'manager', child: Text('Manager')),
          ],
          onChanged: (v) => setState(() => _role = v ?? 'player'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy || _selectedUser == null ? null : _addMember,
          icon: const Icon(Icons.person_add_alt_1), label: const Text('Add to team roster'),
        ),
      ],
    ]),
    message: _message,
    child: _loading ? const Center(child: CircularProgressIndicator()) :
      _teams.isEmpty ? const Text('No teams yet. Create your first team above.') :
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Team roster (${_members.length})', style: const TextStyle(fontWeight: FontWeight.w800)),
        if (_members.isEmpty) const Padding(
          padding: EdgeInsets.all(12), child: Text('No registered players in this roster yet.'),
        ),
        ..._members.map((m) => ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(_profileName(m['user_id'].toString())),
          subtitle: Text((m['member_role'] ?? 'player').toString()),
        )),
      ]),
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
        if (!context.mounted) return;
        final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
        if (t != null) setState(() => _date = DateTime(_date.year, _date.month, _date.day, t.hour, t.minute));
      }, icon: const Icon(Icons.calendar_month), label: Text('Date & time: ${MaterialLocalizations.of(context).formatMediumDate(_date)} • ${TimeOfDay.fromDateTime(_date).format(context)}')),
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
  String? _message, _teamA, _teamB;
  List<Map<String, dynamic>> _teams = [], _events = [];
  String? _eventId;
  @override
  void initState() { super.initState(); _loadTeams(); _loadEvents(); }
  Future<void> _loadTeams() async {
    try { final rows = await _db.from('teams').select().order('name'); if (mounted) setState(() => _teams = List<Map<String, dynamic>>.from(rows)); } catch (_) {}
  }
  Future<void> _loadEvents() async {
    try { final rows = await _db.from('events').select('id,name').order('starts_at', ascending: false); if (mounted) setState(() => _events = List<Map<String, dynamic>>.from(rows)); } catch (_) {}
  }
  Future<List<Map<String, dynamic>>> _load() async =>
      List<Map<String, dynamic>>.from(await _db.from('matches').select().order('created_at', ascending: false));
  Future<void> _create() async {
    final overs = int.tryParse(_overs.text) ?? 7;
    if (_title.text.trim().isEmpty || overs < 1 || overs > 100 || _teamA == null || _teamB == null || _teamA == _teamB) {
      setState(() => _message = 'Enter a match title, choose two different teams and set overs between 1 and 100.'); return;
    }
    setState(() { _busy = true; _message = null; });
    try {
      final row = await _db.from('matches').insert({
        'created_by': _uid, 'title': _title.text.trim(), 'overs_limit': overs,
        'team_a_id': _teamA, 'team_b_id': _teamB, 'event_id': _eventId,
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
      DropdownButtonFormField<String>(initialValue: _teamA, decoration: const InputDecoration(labelText: 'Batting team'), items: _teams.map((t) => DropdownMenuItem<String>(value: t['id'].toString(), child: Text(t['name'].toString()))).toList(), onChanged: (v) => setState(() => _teamA = v)),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(initialValue: _teamB, decoration: const InputDecoration(labelText: 'Bowling team'), items: _teams.where((t) => t['id'].toString() != _teamA).map((t) => DropdownMenuItem<String>(value: t['id'].toString(), child: Text(t['name'].toString()))).toList(), onChanged: (v) => setState(() => _teamB = v)),
      const SizedBox(height: 9),
      DropdownButtonFormField<String>(initialValue: _eventId, decoration: const InputDecoration(labelText: 'Event / series (optional)'), items: _events.map((e) => DropdownMenuItem<String>(value: e['id'].toString(), child: Text(e['name'].toString()))).toList(), onChanged: (v) => setState(() => _eventId = v)),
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
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => WebLiveScoringPage(match: m),
          )),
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
    child: ListView(padding: const EdgeInsets.fromLTRB(16, 20, 16, 24), children: [
      Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: Color(0xffa9bdca))),
      const SizedBox(height: 18),
      Card(child: Padding(padding: const EdgeInsets.all(15), child: action)),
      if (message != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(message!, style: const TextStyle(color: _cyan))),
      const SizedBox(height: 18),
      Text('Your workspace', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      child,
    ]),
  ));
}


class WebLiveScoringPage extends StatefulWidget {
  const WebLiveScoringPage({super.key, required this.match});
  final Map<String, dynamic> match;
  @override
  State<WebLiveScoringPage> createState() => _WebLiveScoringPageState();
}

class _WebLiveScoringPageState extends State<WebLiveScoringPage> {
  Map<String, dynamic>? _innings;
  List<Map<String, dynamic>> _balls = [];
  List<Map<String, dynamic>> _players = [];
  final _newPlayer = TextEditingController();
  String? _strikerId, _nonStrikerId, _bowlerId;
  bool _awaitingIncoming = false, _shuffling = false;
  bool _loading = true;
  bool _saving = false;
  String? _notice;
  RealtimeChannel? _channel;
  String get _matchId => widget.match['id'].toString();

  @override
  void initState() {
    super.initState();
    _load();
    _channel = _db.channel('web-live-$_matchId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'ball_events',
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'match_id', value: _matchId),
        callback: (_) => _refreshBalls(),
      )
      ..subscribe();
  }

  Future<void> _load() async {
    try {
      var innings = await _db.from('innings').select().eq('match_id', _matchId).eq('innings_number', 1).maybeSingle();
      innings ??= await _db.from('innings').insert({
          'match_id': _matchId, 'innings_number': 1,
          'batting_team_id': widget.match['team_a_id'], 'bowling_team_id': widget.match['team_b_id'],
          'total_runs': 0, 'wickets': 0, 'legal_balls': 0,
        }).select().single();
      _innings = Map<String, dynamic>.from(innings);
      await _syncTeamRoster();
      await _shuffleVotedPlayers(silent: true);
      await _refreshBalls();
    } catch (e) {
      _notice = 'Could not open scoring: $e';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _syncTeamRoster() async {
    final teamIds = [widget.match['team_a_id'], widget.match['team_b_id']]
      .where((x) => x != null).map((x) => x.toString()).toSet().toList();
    if (teamIds.isEmpty) return;
    final memberRows = <Map<String, dynamic>>[];
    for (final teamId in teamIds) {
      final rows = await _db.from('team_members').select().eq('team_id', teamId);
      memberRows.addAll(List<Map<String, dynamic>>.from(rows).map((m) => {...m, 'team_id': teamId}));
    }
    final userIds = memberRows.map((m) => m['user_id'].toString()).toSet().toList();
    if (userIds.isEmpty) return;
    final profileRows = await _db.from('profiles').select('id,first_name,last_name').inFilter('id', userIds);
    final existingRows = await _db.from('match_players').select('user_id').eq('match_id', _matchId);
    final existing = existingRows.map((p) => p['user_id']?.toString()).whereType<String>().toSet();
    final profiles = List<Map<String, dynamic>>.from(profileRows);
    final additions = <Map<String, dynamic>>[];
    for (final member in memberRows) {
      final id = member['user_id'].toString();
      if (existing.contains(id)) continue;
      final found = profiles.where((p) => p['id'].toString() == id);
      if (found.isEmpty) continue;
      final p = found.first;
      final name = '${p['first_name'] ?? ''} ${p['last_name'] ?? ''}'.trim();
      additions.add({
        'match_id': _matchId, 'user_id': id,
        'display_name': name.isEmpty ? 'Player' : name,
        'team_id': member['team_id'], 'playing_role': 'player', 'is_active': true,
      });
      existing.add(id);
    }
    if (additions.isNotEmpty) await _db.from('match_players').insert(additions);
  }

  Future<void> _shuffleVotedPlayers({bool silent = false}) async {
    final eventId = widget.match['event_id']?.toString();
    final teamA = widget.match['team_a_id']?.toString();
    final teamB = widget.match['team_b_id']?.toString();
    if (eventId == null || teamA == null || teamB == null) {
      if (!silent && mounted) setState(() => _notice = 'Link this match to an event and select two teams before reshuffling YES-voted players.');
      return;
    }
    if (mounted) setState(() => _shuffling = true);
    try {
      final votes = await _db.from('event_votes').select('user_id').eq('event_id', eventId).eq('response', 'yes');
      final ids = List<Map<String, dynamic>>.from(votes).map((v) => v['user_id'].toString()).toSet().toList();
      if (ids.isEmpty) { if (mounted && !silent) setState(() => _notice = 'No YES-voted players found for this event.'); return; }
      final profiles = await _db.from('profiles').select('id,first_name,last_name').inFilter('id', ids);
      final existingRows = await _db.from('match_players').select('id,user_id,team_id').eq('match_id', _matchId);
      final existing = List<Map<String, dynamic>>.from(existingRows);
      var countA = existing.where((p) => p['team_id']?.toString() == teamA).length;
      var countB = existing.where((p) => p['team_id']?.toString() == teamB).length;
      final ordered = List<Map<String, dynamic>>.from(profiles)..sort((a,b) => ('${a['first_name']} ${a['last_name']}').compareTo('${b['first_name']} ${b['last_name']}'));
      for (final p in ordered) {
        final id = p['id'].toString();
        final found = existing.where((x) => x['user_id']?.toString() == id);
        final target = countA <= countB ? teamA : teamB;
        if (found.isNotEmpty) {
          await _db.from('match_players').update({'team_id': target, 'is_active': true}).eq('id', found.first['id']);
        } else {
          final name = '${p['first_name'] ?? ''} ${p['last_name'] ?? ''}'.trim();
          await _db.from('match_players').insert({'match_id': _matchId, 'user_id': id, 'display_name': name.isEmpty ? 'Player' : name, 'team_id': target, 'playing_role': 'player', 'is_active': true});
        }
        if (target == teamA) { countA++; } else { countB++; }
      }
      await _refreshBalls();
      if (mounted && !silent) setState(() => _notice = 'Re-shuffled ${ids.length} YES-voted players into balanced team sizes. Use team assignments below to swap manually.');
    } catch (e) { if (mounted && !silent) setState(() => _notice = 'Could not reshuffle voted players: $e'); }
    finally { if (mounted) setState(() => _shuffling = false); }
  }

  Future<void> _movePlayer(String playerId, String? teamId) async {
    if (teamId == null) return;
    try {
      await _db.from('match_players').update({'team_id': teamId}).eq('id', playerId);
      await _refreshBalls();
      if (mounted) setState(() => _notice = 'Player moved to the selected team.');
    } catch (e) { if (mounted) setState(() => _notice = 'Could not move player: $e'); }
  }

  String _commentary(Map<String, dynamic> ball) {
    final batter = _playerName(ball['striker_id']?.toString());
    final bowler = _playerName(ball['bowler_id']?.toString());
    final runs = (ball['batter_runs'] as num?)?.toInt() ?? 0;
    final extra = (ball['extra_runs'] as num?)?.toInt() ?? 0;
    if (ball['is_wicket'] == true) return 'WICKET! ${ball['dismissal_type'] ?? 'Dismissal'} — $batter dismissed by $bowler.';
    if (ball['extra_type'] == 'wide') return 'Wide ball from $bowler. One extra run.';
    if (ball['extra_type'] == 'no_ball') return 'No-ball from $bowler. Custom no-ball scoring rule applied.';
    if (ball['extra_type'] == 'bye' || ball['extra_type'] == 'leg_bye') return '$extra ${ball['extra_type']} run(s).';
    if (runs == 6) return 'SIX! $batter launches $bowler over the boundary.';
    if (runs == 4) return 'FOUR! $batter finds the boundary.';
    if (runs > 0) return '$batter takes $runs run(s) off $bowler.';
    return 'Dot ball. $bowler keeps it tight to $batter.';
  }

  int _playerImpact(String playerId) {
    var runs = 0, wickets = 0;
    for (final b in _balls) {
      if (b['striker_id']?.toString() == playerId) runs += (b['batter_runs'] as num?)?.toInt() ?? 0;
      if (b['bowler_id']?.toString() == playerId && b['is_wicket'] == true && !['run_out','retired_hurt'].contains(b['dismissal_type'])) wickets++;
    }
    return runs + wickets * 20;
  }

  Future<String> _seriesLeader() async {
    final eventId = widget.match['event_id']?.toString();
    if (eventId == null) return 'Link this match to an event to calculate the series leader.';
    try {
      final matchRows = await _db.from('matches').select('id').eq('event_id', eventId);
      final matchIds = List<Map<String, dynamic>>.from(matchRows).map((m) => m['id'].toString()).toList();
      if (matchIds.isEmpty) return 'No matches found in this event yet.';
      final playerRows = await _db.from('match_players').select('id,user_id,display_name').inFilter('match_id', matchIds);
      final idToUser = <String,String>{};
      final names = <String,String>{};
      for (final p in List<Map<String,dynamic>>.from(playerRows)) {
        final user = p['user_id']?.toString() ?? p['id'].toString();
        idToUser[p['id'].toString()] = user;
        names[user] = p['display_name']?.toString() ?? 'Player';
      }
      final ballRows = await _db.from('ball_events').select('striker_id,bowler_id,batter_runs,is_wicket,dismissal_type').inFilter('match_id', matchIds);
      final impact = <String,int>{};
      for (final b in List<Map<String,dynamic>>.from(ballRows)) {
        final batter = idToUser[b['striker_id']?.toString() ?? ''];
        if (batter != null) impact[batter] = (impact[batter] ?? 0) + ((b['batter_runs'] as num?)?.toInt() ?? 0);
        final bowler = idToUser[b['bowler_id']?.toString() ?? ''];
        if (bowler != null && b['is_wicket'] == true && !['run_out','retired_hurt'].contains(b['dismissal_type'])) impact[bowler] = (impact[bowler] ?? 0) + 20;
      }
      if (impact.isEmpty) return 'Series leaderboard will appear after deliveries are scored.';
      final best = impact.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
      return '${names[best.first.key] ?? 'Player'} • impact ${best.first.value} across ${matchIds.length} match(es), provisional.';
    } catch (e) { return 'Series leaderboard unavailable: $e'; }
  }

  String get _topPerformer {
    if (_players.isEmpty || _balls.isEmpty) return 'Awaiting match data';
    final sorted = [..._players]..sort((a,b) => _playerImpact(b['id'].toString()).compareTo(_playerImpact(a['id'].toString())));
    final best = sorted.first;
    return '${best['display_name']} • impact ${_playerImpact(best['id'].toString())} (provisional)';
  }

  Future<void> _refreshBalls() async {
    try {
      if (_innings != null) {
        final latest = await _db.from('innings').select()
          .eq('id', _innings!['id']).maybeSingle();
        if (latest != null) _innings = Map<String, dynamic>.from(latest);
      }
      final playerRows = await _db.from('match_players').select()
        .eq('match_id', _matchId).order('display_name');
      final rows = await _db.from('ball_events').select()
        .eq('match_id', _matchId).eq('innings_id', _innings?['id'])
        .order('sequence_no');
      if (mounted) {
        setState(() {
        _players = List<Map<String, dynamic>>.from(playerRows);
        _balls = List<Map<String, dynamic>>.from(rows);
        final ids = _players.map((p) => p['id'].toString()).toSet();
        if (!_awaitingIncoming && (_strikerId == null || !ids.contains(_strikerId))) _strikerId = _players.where((p) => p['is_active'] == true).isEmpty ? null : _players.firstWhere((p) => p['is_active'] == true)['id'].toString();
        if (_nonStrikerId == null || !ids.contains(_nonStrikerId) || _nonStrikerId == _strikerId) {
          final other = _players.where((p) => p['is_active'] == true && p['id'].toString() != _strikerId);
          _nonStrikerId = other.isEmpty ? null : other.first['id'].toString();
        }
        if (_bowlerId == null || !ids.contains(_bowlerId) || _players.where((p) => p['id'].toString() == _bowlerId && p['is_active'] == true).isEmpty) { final active = _players.where((p) => p['is_active'] == true).toList(); _bowlerId = active.length > 2 ? active.last['id'].toString() : null; }
        });
      }
    } catch (_) {}
  }

  Future<void> _record({int batter = 0, int extra = 0, String extraType = 'none', bool wicket = false, String? dismissal}) async {
    if (_saving || _innings == null) return;
    if (_strikerId == null || _nonStrikerId == null || _bowlerId == null || _strikerId == _nonStrikerId) {
      setState(() => _notice = 'Add players and select a different striker, non-striker and bowler before scoring.');
      return;
    }
    setState(() { _saving = true; _notice = null; });
    final striker = _strikerId!;
    final nonStriker = _nonStrikerId!;
    final bowler = _bowlerId!;
    final legalBefore = (_innings!['legal_balls'] as num?)?.toInt() ?? 0;
    final legal = extraType != 'wide' && extraType != 'no_ball';
    final legalAfter = legalBefore + (legal ? 1 : 0);
    try {
      final all = await _db.from('ball_events').select('sequence_no')
        .eq('match_id', _matchId).order('sequence_no', ascending: false).limit(1);
      final sequence = (all.isEmpty ? 0 : (all.first['sequence_no'] as num).toInt()) + 1;
      await _db.from('ball_events').insert({
        'match_id': _matchId, 'innings_id': _innings!['id'],
        'sequence_no': sequence, 'over_number': legalBefore ~/ 6 + 1,
        'legal_ball_number': legal ? legalBefore % 6 + 1 : null,
        'striker_id': striker, 'non_striker_id': nonStriker, 'bowler_id': bowler,
        'batter_runs': batter, 'extra_type': extraType, 'extra_runs': extra,
        'is_wicket': wicket, 'dismissal_type': dismissal,
        'dismissed_player_id': wicket ? striker : null,
        'is_legal': legal, 'event_time': DateTime.now().toUtc().toIso8601String(),
        'created_by': _uid,
      });
      final teamRuns = batter + extra;
      await _db.from('innings').update({
        'total_runs': ((_innings!['total_runs'] as num?)?.toInt() ?? 0) + teamRuns,
        'wickets': ((_innings!['wickets'] as num?)?.toInt() ?? 0) + (wicket ? 1 : 0),
        'legal_balls': legalAfter,
      }).eq('id', _innings!['id']);
      _innings!['total_runs'] = ((_innings!['total_runs'] as num?)?.toInt() ?? 0) + teamRuns;
      _innings!['wickets'] = ((_innings!['wickets'] as num?)?.toInt() ?? 0) + (wicket ? 1 : 0);
      _innings!['legal_balls'] = legalAfter;
      if (!wicket) {
        final rotate = batter.isOdd || ((extraType == 'wide' || extraType == 'bye' || extraType == 'leg_bye') && extra.isOdd);
        if (rotate) {
          _strikerId = nonStriker;
          _nonStrikerId = striker;
        }
        if (legal && legalAfter > 0 && legalAfter % 6 == 0) {
          final swap = _strikerId;
          _strikerId = _nonStrikerId;
          _nonStrikerId = swap;
          _notice = 'Over complete: strike rotated. Select the next bowler.';
        }
      } else {
        await _db.from('match_players').update({'is_active': false}).eq('id', striker);
        _strikerId = null;
        _awaitingIncoming = true;
        _notice = 'Wicket recorded. Select an incoming batter below.';
      }
      await _refreshBalls();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _notice = 'Could not save ball: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _playerName(String? id) {
    final matches = _players.where((p) => p['id'].toString() == id);
    return matches.isEmpty ? 'Not selected' : matches.first['display_name'].toString();
  }

  Future<void> _addPlayer() async {
    final name = _newPlayer.text.trim();
    if (name.isEmpty) return;
    try {
      await _db.from('match_players').insert({
        'match_id': _matchId, 'display_name': name, 'playing_role': 'player', 'is_active': true,
      });
      _newPlayer.clear();
      await _refreshBalls();
      if (mounted) setState(() => _notice = '$name added to this match roster.');
    } catch (e) {
      if (mounted) setState(() => _notice = 'Could not add player: $e');
    }
  }

  Widget _playerPicker(String label, String? value, ValueChanged<String?> changed, {String? exclude}) {
    final options = _players.where((p) => p['is_active'] == true && p['id'].toString() != exclude).toList();
    return DropdownButtonFormField<String>(
      initialValue: options.any((p) => p['id'].toString() == value) ? value : null,
      decoration: InputDecoration(labelText: label),
      items: options.map((p) => DropdownMenuItem<String>(
        value: p['id'].toString(), child: Text(p['display_name'].toString()),
      )).toList(),
      onChanged: changed,
    );
  }

  @override
  void dispose() {
    _newPlayer.dispose();
    if (_channel != null) _db.removeChannel(_channel!);
    super.dispose();
  }

  String get _overs {
    final n = _innings?['legal_balls'] as int? ?? 0;
    return '${n ~/ 6}.${n % 6}';
  }

  Widget _dashCard(String title, Widget child, {IconData icon = Icons.dashboard_rounded}) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xff0d2038),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xff24577c), width: 1.2),
          boxShadow: const [BoxShadow(color: Color(0x220078c8), blurRadius: 14)],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(icon, color: _cyan, size: 19), const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .4)))]),
          const SizedBox(height: 12), child,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final runs = (_innings?['total_runs'] as num?)?.toInt() ?? 0;
    final wickets = (_innings?['wickets'] as num?)?.toInt() ?? 0;
    final legalBalls = (_innings?['legal_balls'] as num?)?.toInt() ?? 0;
    final limit = widget.match['overs_limit'] ?? 7;
    final matchInfo = _dashCard('MATCH CONTROL', Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.match['title']?.toString() ?? 'CricketPro Live match',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 5),
        Text('Join code: ${widget.match['join_code'] ?? 'Not available'}',
            style: const TextStyle(color: Color(0xffb5cbd9))),
        const SizedBox(height: 4),
        Text('${widget.match['overs_limit'] ?? 7} overs • ${widget.match['status'] ?? 'created'}',
            style: const TextStyle(color: Color(0xffb5cbd9))),
      ],
    ), icon: Icons.event_note_rounded);

    final selectors = _dashCard('PLAYER ATTRIBUTION', Column(children: [
      _playerPicker('Striker', _strikerId, (v) => setState(() => _strikerId = v), exclude: _nonStrikerId),
      const SizedBox(height: 8),
      _playerPicker('Non-striker', _nonStrikerId, (v) => setState(() => _nonStrikerId = v), exclude: _strikerId),
      const SizedBox(height: 8),
      _playerPicker('Bowler', _bowlerId, (v) => setState(() => _bowlerId = v)),
      const SizedBox(height: 8),
      TextField(
        controller: _newPlayer,
        decoration: const InputDecoration(
          labelText: 'Add match player',
          hintText: 'Player display name',
          prefixIcon: Icon(Icons.person_add_alt_1_rounded),
        ),
      ),
      const SizedBox(height: 6),
      Align(
        alignment: Alignment.centerRight,
        child: OutlinedButton.icon(
          onPressed: _saving ? null : _addPlayer,
          icon: const Icon(Icons.add),
          label: const Text('Add player'),
        ),
      ),
      if (_awaitingIncoming) ...[
        const SizedBox(height: 8),
        _playerPicker('Incoming batter', null, (v) => setState(() { _strikerId = v; _awaitingIncoming = false; _notice = 'Incoming batter selected.'; }), exclude: _nonStrikerId),
      ],
    ]), icon: Icons.groups_rounded);

    final score = _dashCard('LIVE MATCH SCORE', Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        Expanded(child: Text(widget.match['team_a_name']?.toString() ?? 'Team A', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900))),
        const Text('VS', style: TextStyle(color: _cyan, fontWeight: FontWeight.w900)),
        Expanded(child: Text(widget.match['team_b_name']?.toString() ?? 'Team B', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 5),
      Text('$runs/$wickets', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, height: 1.1)),
      Text('$_overs / $limit overs', style: const TextStyle(fontSize: 16, color: Color(0xffc0d4e0))),
      const SizedBox(height: 8),
      Wrap(alignment: WrapAlignment.center, spacing: 12, children: [
        Text('$legalBalls legal balls', style: const TextStyle(color: _cyan)),
        Text('CRR: ${legalBalls == 0 ? '0.00' : (runs * 6 / legalBalls).toStringAsFixed(2)}'),
      ]),
    ]), icon: Icons.sports_cricket_rounded);

    final scoring = _dashCard('RECORD BALL', Column(children: [
      GridView.count(
        crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1.5,
        children: [
          for (final n in [0, 1, 2, 3, 4, 6])
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: n == 4 ? const Color(0xff078454) : n == 6 ? const Color(0xff76169a) : const Color(0xff193c5e),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: const BorderSide(color: Color(0xff4c9ac8))),
                textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              onPressed: _saving ? null : () => _record(batter: n), child: Text('$n'),
            ),
        ],
      ),
      const SizedBox(height: 14),
      const Align(alignment: Alignment.centerLeft, child: Text('EXTRAS', style: TextStyle(color: _cyan, fontWeight: FontWeight.w900))),
      const SizedBox(height: 7),
      Wrap(spacing: 7, runSpacing: 7, children: [
        OutlinedButton(onPressed: _saving ? null : () => _record(extra: 1, extraType: 'wide'), child: const Text('WD +1')),
        OutlinedButton(onPressed: _saving ? null : () => _record(extraType: 'no_ball'), child: const Text('NB +0')),
        OutlinedButton(onPressed: _saving ? null : () => _record(extra: 1, extraType: 'bye'), child: const Text('BYE +1')),
        OutlinedButton(onPressed: _saving ? null : () => _record(extra: 1, extraType: 'leg_bye'), child: const Text('LB +1')),
      ]),
      const SizedBox(height: 12),
      const Align(alignment: Alignment.centerLeft, child: Text('WICKET', style: TextStyle(color: Color(0xffff9bad), fontWeight: FontWeight.w900))),
      Wrap(spacing: 6, children: [
        for (final type in ['bowled', 'caught', 'lbw', 'run_out'])
          OutlinedButton(onPressed: _saving ? null : () => _record(wicket: true, dismissal: type), child: Text(type.replaceAll('_', ' '))),
      ]),
      if (_saving) const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
      if (_notice != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_notice!, style: const TextStyle(color: _cyan))),
    ]), icon: Icons.edit_note_rounded);

    final roster = _dashCard('TEAM BALANCING & SWAPS', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      FilledButton.tonalIcon(
        onPressed: _shuffling ? null : () => _shuffleVotedPlayers(),
        icon: const Icon(Icons.shuffle_rounded),
        label: Text(_shuffling ? 'Re-shuffling…' : 'Re-shuffle YES-voted players'),
      ),
      const SizedBox(height: 8),
      ..._players.map((p) => Row(children: [
        Expanded(child: Text(p['display_name'].toString(), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
        SizedBox(width: 108, child: DropdownButton<String>(
          isExpanded: true,
          value: [widget.match['team_a_id']?.toString(), widget.match['team_b_id']?.toString()].contains(p['team_id']?.toString()) ? p['team_id'].toString() : null,
          hint: const Text('Team'),
          items: [
            if (widget.match['team_a_id'] != null) DropdownMenuItem(value: widget.match['team_a_id'].toString(), child: const Text('Team A')),
            if (widget.match['team_b_id'] != null) DropdownMenuItem(value: widget.match['team_b_id'].toString(), child: const Text('Team B')),
          ],
          onChanged: (v) => _movePlayer(p['id'].toString(), v),
        )),
      ])),
    ]), icon: Icons.swap_horiz_rounded);

    final commentary = _dashCard('LIVE COMMENTARY', Column(children: [
      if (_balls.isEmpty) const Text('Waiting for the first delivery…'),
      ..._balls.reversed.take(12).map((b) => ListTile(
        dense: true, contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(radius: 15, backgroundColor: const Color(0xff174b70), child: Text('${b['sequence_no']}')),
        title: Text(_commentary(b), style: const TextStyle(fontSize: 13)),
        subtitle: Text('Over ${b['over_number'] ?? 1}', style: const TextStyle(color: Color(0xff8fa8b8), fontSize: 10)),
      )),
    ]), icon: Icons.graphic_eq_rounded);

    final intelligence = _dashCard('AI INSIGHTS & PLAYER AWARDS', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Provisional Man of the Match: $_topPerformer', style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('Today’s top performer: $_topPerformer'),
      const SizedBox(height: 6),
      FutureBuilder<String>(future: _seriesLeader(), builder: (context, snap) => Text('Man of the Series: ${snap.data ?? 'Calculating…'}')),
      const Divider(height: 18),
      Text('Coach insight: ${runs == 0 ? 'Start scoring to generate match insights.' : 'The innings is $runs/$wickets after $_overs overs. Impact combines batter runs and credited wickets. This is rule-based, not a trained prediction model.'}',
        style: const TextStyle(color: Color(0xffb8cedb), height: 1.4)),
    ]), icon: Icons.auto_awesome_rounded);

    final scorecard = _dashCard('SCORECARD', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('BATTER  •  RUNS  •  BALLS  •  4s  •  6s'),
      const Divider(),
      ..._players.map((p) {
        final id = p['id'].toString();
        final deliveries = _balls.where((b) => b['striker_id']?.toString() == id).toList();
        final batRuns = deliveries.fold<int>(0, (sum, b) => sum + ((b['batter_runs'] as num?)?.toInt() ?? 0));
        final faced = deliveries.where((b) => b['extra_type'] != 'wide').length;
        final fours = deliveries.where((b) => (b['batter_runs'] as num?)?.toInt() == 4).length;
        final sixes = deliveries.where((b) => (b['batter_runs'] as num?)?.toInt() == 6).length;
        return Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text('${p['display_name']}   $batRuns   $faced   $fours   $sixes'));
      }),
      const Divider(),
      const Text('RECENT DELIVERIES', style: TextStyle(color: _cyan, fontWeight: FontWeight.w900)),
      ..._balls.reversed.take(6).map((b) => Text(_commentary(b), style: const TextStyle(fontSize: 12))),
    ]), icon: Icons.table_chart_rounded);

    final currentOverNumber = legalBalls ~/ 6 + 1;
    final overBalls = _balls.where((b) => (b['over_number'] as num?)?.toInt() == currentOverNumber).toList();
    final overTimeline = _dashCard('THIS OVER  •  $currentOverNumber', Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final ball in overBalls)
          Container(
            width: 37, height: 37,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ball['is_wicket'] == true ? const Color(0xff9d263c)
                : ball['extra_type'] == 'wide' ? const Color(0xff8a5a12)
                : (ball['batter_runs'] == 4) ? const Color(0xff087b58)
                : (ball['batter_runs'] == 6) ? const Color(0xff76249a)
                : const Color(0xff203f5c),
              border: Border.all(color: const Color(0xff66c8f4), width: 1.1),
            ),
            child: Text(
              ball['is_wicket'] == true ? 'W'
                : ball['extra_type'] == 'wide' ? 'WD'
                : ball['extra_type'] == 'no_ball' ? 'NB'
                : ball['extra_type'] == 'bye' ? 'B'
                : ball['extra_type'] == 'leg_bye' ? 'LB'
                : '${(ball['batter_runs'] as num?)?.toInt() ?? 0}',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
            ),
          ),
        if (overBalls.isEmpty) const Text('Waiting for the first delivery', style: TextStyle(color: Color(0xffa9bfce))),
      ],
    ), icon: Icons.timeline_rounded);

    final battingTable = _dashCard('BATTING', Column(children: [
      const Row(children: [
        Expanded(flex: 3, child: Text('BATTER', style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
        Expanded(child: Text('R', textAlign: TextAlign.center, style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
        Expanded(child: Text('B', textAlign: TextAlign.center, style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
        Expanded(child: Text('SR', textAlign: TextAlign.right, style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
      ]),
      const Divider(height: 15),
      ..._players.where((p) => _balls.any((b) => b['striker_id']?.toString() == p['id'].toString()) || p['id'].toString() == _strikerId || p['id'].toString() == _nonStrikerId).map((p) {
        final id = p['id'].toString();
        final facedBalls = _balls.where((b) => b['striker_id']?.toString() == id && b['extra_type'] != 'wide').toList();
        final playerRuns = facedBalls.fold<int>(0, (sum, b) => sum + ((b['batter_runs'] as num?)?.toInt() ?? 0));
        final sr = facedBalls.isEmpty ? 0.0 : playerRuns * 100 / facedBalls.length;
        final onStrike = id == _strikerId;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(flex: 3, child: Text('${p['display_name']}${onStrike ? '  •' : ''}', overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: onStrike ? FontWeight.w900 : FontWeight.w600))),
            Expanded(child: Text('$playerRuns', textAlign: TextAlign.center)),
            Expanded(child: Text('${facedBalls.length}', textAlign: TextAlign.center)),
            Expanded(child: Text(sr.toStringAsFixed(1), textAlign: TextAlign.right)),
          ]),
        );
      }),
      if (_players.isEmpty) const Text('Add players to start the scorecard.', style: TextStyle(color: Color(0xff9db3c0))),
    ]), icon: Icons.sports_cricket_rounded);

    final bowlingTable = _dashCard('BOWLING', Column(children: [
      const Row(children: [
        Expanded(flex: 3, child: Text('BOWLER', style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
        Expanded(child: Text('O', textAlign: TextAlign.center, style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
        Expanded(child: Text('R', textAlign: TextAlign.center, style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
        Expanded(child: Text('W', textAlign: TextAlign.right, style: TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.w900))),
      ]),
      const Divider(height: 15),
      ..._players.where((p) => _balls.any((b) => b['bowler_id']?.toString() == p['id'].toString())).map((p) {
        final id = p['id'].toString();
        final deliveries = _balls.where((b) => b['bowler_id']?.toString() == id).toList();
        final legal = deliveries.where((b) => b['is_legal'] == true).length;
        final conceded = deliveries.fold<int>(0, (sum, b) => sum + ((b['batter_runs'] as num?)?.toInt() ?? 0) + ((b['extra_type'] == 'bye' || b['extra_type'] == 'leg_bye') ? 0 : ((b['extra_runs'] as num?)?.toInt() ?? 0)));
        final wicketsTaken = deliveries.where((b) => b['is_wicket'] == true && b['dismissal_type'] != 'run_out').length;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(flex: 3, child: Text(p['display_name'].toString(), overflow: TextOverflow.ellipsis)),
            Expanded(child: Text('${legal ~/ 6}.${legal % 6}', textAlign: TextAlign.center)),
            Expanded(child: Text('$conceded', textAlign: TextAlign.center)),
            Expanded(child: Text('$wicketsTaken', textAlign: TextAlign.right)),
          ]),
        );
      }),
      if (!_balls.any((b) => b['bowler_id'] != null)) const Text('Bowling figures appear after the first delivery.', style: TextStyle(color: Color(0xff9db3c0))),
    ]), icon: Icons.sports_handball_rounded);

    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      backgroundColor: const Color(0xff050f1e),
      appBar: AppBar(
        backgroundColor: const Color(0xff071426),
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: Row(children: [
          const Icon(Icons.sports_cricket_rounded, color: _cyan, size: 25),
          const SizedBox(width: 9),
          const Expanded(child: Text('CricketPro Live', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xff7b1428), borderRadius: BorderRadius.circular(20)),
            child: const Text('● LIVE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
          ),
        ]),
        actions: [
          IconButton(tooltip: 'Local camera recording', icon: const Icon(Icons.videocam_rounded),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const WebCameraRecordPage()))),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(builder: (context, c) {
        final desktop = c.maxWidth >= 1200;
        final tablet = c.maxWidth >= 820;
        if (desktop) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 245, child: ListView(children: [
                matchInfo, const SizedBox(height: 10), selectors, const SizedBox(height: 10), roster,
              ])),
              const SizedBox(width: 12),
              Expanded(child: ListView(children: [
                score, const SizedBox(height: 10), overTimeline, const SizedBox(height: 10),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: battingTable), const SizedBox(width: 10), Expanded(child: bowlingTable),
                ]),
                const SizedBox(height: 10), scorecard, const SizedBox(height: 10), commentary, const SizedBox(height: 10), intelligence,
              ])),
              const SizedBox(width: 12),
              SizedBox(width: 330, child: ListView(children: [scoring])),
            ]),
          );
        }
        if (tablet) {
          return ListView(padding: const EdgeInsets.all(12), children: [
            score, const SizedBox(height: 10), overTimeline,
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(children: [matchInfo, const SizedBox(height: 10), selectors, const SizedBox(height: 10), roster])),
              const SizedBox(width: 10),
              Expanded(child: Column(children: [scoring])),
            ]),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: battingTable), const SizedBox(width: 10), Expanded(child: bowlingTable),
            ]),
            const SizedBox(height: 10), scorecard, const SizedBox(height: 10), commentary, const SizedBox(height: 10), intelligence,
          ]);
        }
        return ListView(padding: const EdgeInsets.all(12), children: [
          score, const SizedBox(height: 10), overTimeline,
          const SizedBox(height: 10), scoring,
          const SizedBox(height: 10), matchInfo, const SizedBox(height: 10), selectors,
          const SizedBox(height: 10), battingTable, const SizedBox(height: 10), bowlingTable,
          const SizedBox(height: 10), roster, const SizedBox(height: 10), scorecard,
          const SizedBox(height: 10), commentary, const SizedBox(height: 10), intelligence,
        ]);
      }),
    );
  }
}


class WebCameraRecordPage extends StatefulWidget {
  const WebCameraRecordPage({super.key});
  @override
  State<WebCameraRecordPage> createState() => _WebCameraRecordPageState();
}

class _WebCameraRecordPageState extends State<WebCameraRecordPage> {
  CameraController? _camera;
  VideoPlayerController? _video;
  bool _recording = false;
  bool _initializing = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final devices = await availableCameras();
      if (devices.isEmpty) throw StateError('No camera detected.');
      _camera = CameraController(devices.first, ResolutionPreset.high, enableAudio: true);
      await _camera!.initialize();
    } catch (e) {
      _error = 'Camera unavailable: $e. Allow camera and microphone access in your browser.';
    } finally {
      if (mounted) setState(() => _initializing = false);
    }
  }

  Future<void> _toggle() async {
    try {
      if (!_recording) {
        await _camera!.startVideoRecording();
        if (mounted) setState(() => _recording = true);
      } else {
        final clip = await _camera!.stopVideoRecording();
        _video?.dispose();
        _video = VideoPlayerController.networkUrl(Uri.parse(clip.path));
        await _video!.initialize();
        if (mounted) setState(() => _recording = false);
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Recording failed: $e');
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Local camera recording')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      if (_error != null) Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
      if (_video != null && _video!.value.isInitialized) ...[
        AspectRatio(aspectRatio: _video!.value.aspectRatio, child: VideoPlayer(_video!)),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () {
            if (_video!.value.isPlaying) {
              _video!.pause();
            } else {
              _video!.play();
            }
            setState(() {});
          },
          icon: Icon(_video!.value.isPlaying ? Icons.pause : Icons.play_arrow),
          label: const Text('Play / pause recording'),
        ),
        OutlinedButton(
          onPressed: () => setState(() { _video?.dispose(); _video = null; }),
          child: const Text('Record another clip'),
        ),
        const Text('The clip is held locally in this browser session and is not uploaded to Supabase. Browser file export and rolling DRS buffer are not yet included.'),
      ] else if (_initializing)
        const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
      else if (_camera != null && _camera!.value.isInitialized) ...[
        AspectRatio(aspectRatio: _camera!.value.aspectRatio, child: CameraPreview(_camera!)),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _toggle,
          icon: Icon(_recording ? Icons.stop : Icons.fiber_manual_record),
          label: Text(_recording ? 'Stop and preview' : 'Start recording'),
        ),
      ],
    ]),
  );
}
