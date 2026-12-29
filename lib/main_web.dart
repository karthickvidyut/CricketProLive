import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'web_workflows.dart';

const _bg = Color(0xff050f1e);
const _panel = Color(0xff10223a);
const _cyan = Color(0xff59d7ff);
const _blue = Color(0xff0879d8);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final url = const String.fromEnvironment('SUPABASE_URL');
  final key = const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (url.startsWith('https://') && key.startsWith('sb_publishable_')) {
    await Supabase.initialize(url: url, publishableKey: key);
  }
  runApp(const CricketProWebApp());
}

class CricketProWebApp extends StatelessWidget {
  const CricketProWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _cyan,
        brightness: Brightness.dark,
        surface: _panel,
      ),
      cardTheme: CardThemeData(
        color: _panel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xff24445c)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xff142942),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    return MaterialApp(
      title: 'CricketPro Live',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: const WebHome(),
    );
  }
}

class WebHome extends StatefulWidget {
  const WebHome({super.key});

  @override
  State<WebHome> createState() => _WebHomeState();
}

class _WebHomeState extends State<WebHome> {
  int _selected = 0;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    if (Supabase.instance.isInitialized) {
      _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  bool get _cloudReady => Supabase.instance.isInitialized;
  User? get _user => _cloudReady ? Supabase.instance.client.auth.currentUser : null;

  static const _sections = [
    ('Overview', Icons.dashboard_rounded),
    ('Matches', Icons.sports_cricket_rounded),
    ('Teams & Players', Icons.groups_rounded),
    ('Events', Icons.event_available_rounded),
    ('My Profile', Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _sideBar(),
            Expanded(
              child: Column(
                children: [
                  _topBar(wide),
                  Expanded(child: _page()),
                  if (!wide) _bottomNav(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sideBar() => Container(
        width: 238,
        padding: const EdgeInsets.fromLTRB(16, 22, 12, 16),
        decoration: const BoxDecoration(
          color: Color(0xff071426),
          border: Border(right: BorderSide(color: Color(0xff1d394e))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _brand(),
            const SizedBox(height: 32),
            ...List.generate(_sections.length, (i) => _navItem(i)),
            const Spacer(),
            const Text('CRICKETPRO LIVE  •  WEB',
                style: TextStyle(color: Color(0xff718b9d), fontSize: 10, letterSpacing: 1)),
          ],
        ),
      );

  Widget _brand({bool compact = false}) => Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_cyan, _blue]),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.sports_cricket_rounded, color: Colors.white, size: 25),
          ),
          SizedBox(width: compact ? 7 : 11),
          const Expanded(
            child: Text('CricketPro Live',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, height: 1.05)),
          ),
        ],
      );

  Widget _navItem(int index) {
    final active = _selected == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: ListTile(
        selected: active,
        selectedTileColor: const Color(0xff193b5b),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        leading: Icon(_sections[index].$2, color: active ? _cyan : const Color(0xff91a6b4)),
        title: Text(_sections[index].$1,
            style: TextStyle(fontWeight: active ? FontWeight.w800 : FontWeight.w600)),
        onTap: () => setState(() => _selected = index),
      ),
    );
  }

  Widget _topBar(bool wide) => Container(
        height: wide ? 76 : 66,
        padding: EdgeInsets.symmetric(horizontal: wide ? 28 : 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xff1d394e))),
        ),
        child: Row(
          children: [
            if (!wide) _brand(compact: true) else Text(_sections[_selected].$1,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 8, vertical: wide ? 8 : 6),
              decoration: BoxDecoration(
                color: _panel,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xff29465b)),
              ),
              child: Row(
                children: [
                  Icon(_user == null ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
                      size: 16, color: _user == null ? Colors.orangeAccent : _cyan),
                  const SizedBox(width: 7),
                  if (wide) Text(_user == null ? 'Not signed in' : 'Cloud connected',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            SizedBox(width: wide ? 12 : 7),
            CircleAvatar(
              radius: wide ? 20 : 17,
              backgroundColor: const Color(0xff174b70),
              child: Text(_user?.email?.substring(0, 1).toUpperCase() ?? 'P',
                  style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      );

  Widget _page() {
    if (_selected == 4) return _profilePage();
    if (!_cloudReady) {
      return const _AuthPanel(message: 'Supabase is not configured. Configure the existing GitHub Actions build secrets to enable cloud workflows.');
    }
    if (_user == null) return const _AuthPanel(message: 'Sign in to access teams, events and matches.');
    if (_selected == 1) return const WebMatchesPage();
    if (_selected == 2) return const WebTeamsPage();
    if (_selected == 3) return const WebEventsPage();
    return _overview();
  }

  Widget _overview() => LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 820;
        final player = (_user?.email?.split('@').first ?? 'Player').replaceAll('.', ' ');
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 30 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WELCOME BACK, ${player.toUpperCase()}',
                            style: const TextStyle(color: _cyan, fontSize: 10,
                                letterSpacing: 1.7, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text('Your cricket command centre',
                            style: TextStyle(fontSize: wide ? 29 : 23,
                                fontWeight: FontWeight.w900)),
                        const SizedBox(height: 5),
                        const Text('Manage your squad, organise games and follow every delivery.',
                            style: TextStyle(color: Color(0xffa9bfce), height: 1.4)),
                      ],
                    ),
                  ),
                  if (wide)
                    FilledButton.icon(
                      onPressed: () => setState(() => _selected = 1),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Open match centre'),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(wide ? 27 : 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xff14517a), Color(0xff0d2945), Color(0xff0a192c)],
                  ),
                  border: Border.all(color: const Color(0xff347eaa)),
                  boxShadow: const [BoxShadow(color: Color(0x2600a6e8), blurRadius: 25, offset: Offset(0, 10))],
                ),
                child: wide
                    ? Row(children: [
                        Expanded(child: _heroCopy(wide)),
                        const SizedBox(width: 20),
                        Container(
                          width: 150, height: 150,
                          decoration: BoxDecoration(
                            color: const Color(0x2226c8ff),
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: const Color(0x6659d7ff)),
                          ),
                          child: const Icon(Icons.sports_cricket_rounded, size: 86, color: _cyan),
                        ),
                      ])
                    : _heroCopy(wide),
              ),
              const SizedBox(height: 25),
              Row(children: [
                const Expanded(child: Text('WORKSPACE',
                    style: TextStyle(fontSize: 12, letterSpacing: 1.6,
                        color: Color(0xff8ba8ba), fontWeight: FontWeight.w900))),
                Text('4 CORE AREAS', style: TextStyle(fontSize: 10,
                    color: Color(0xff68899e), fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: wide ? 2 : 1,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: wide ? 2.45 : 3.15,
                crossAxisSpacing: 13,
                mainAxisSpacing: 13,
                children: [
                  _featureCard('Live match centre', 'Create matches, join by code and score ball by ball',
                      Icons.sports_cricket_rounded, () => setState(() => _selected = 1)),
                  _featureCard('Teams & players', 'Build team rosters and manage player availability',
                      Icons.groups_rounded, () => setState(() => _selected = 2)),
                  _featureCard('Events & voting', 'Schedule cricket events and collect YES / NO votes',
                      Icons.event_available_rounded, () => setState(() => _selected = 3)),
                  _featureCard('Player profile', 'Maintain your player details and preferred ground',
                      Icons.badge_rounded, () => setState(() => _selected = 4)),
                ],
              ),
              const SizedBox(height: 24),
              const Text('MATCH-DAY TOOLKIT',
                  style: TextStyle(fontSize: 12, letterSpacing: 1.6,
                      color: Color(0xff8ba8ba), fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              _toolkitTile(Icons.videocam_rounded, 'Camera recording',
                  'Browser camera preview and local recording are available. Export and persistent clip storage still need completion.',
                  const Color(0xff59d7ff)),
              const SizedBox(height: 9),
              _toolkitTile(Icons.video_library_rounded, 'Dual-camera DRS',
                  'Bowler-side and batting-side 30-second replay capture and device-to-device transfer are not yet implemented.',
                  const Color(0xffffc36b)),
              const SizedBox(height: 9),
              _toolkitTile(Icons.wifi_off_rounded, 'Offline match continuity',
                  'Offline queue, local Wi-Fi fallback and reconnect-safe event synchronisation remain to be built and tested.',
                  const Color(0xffffc36b)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xff0b1b2d),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xff25465f)),
                ),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.verified_user_rounded, color: _cyan, size: 20),
                  SizedBox(width: 11),
                  Expanded(child: Text(
                    'Cloud data is powered by Supabase. Match scoring and team/event workflows are available in this web build; camera DRS, offline LAN sync and complete innings/result workflows still require implementation and device testing.',
                    style: TextStyle(color: Color(0xffb7cad6), height: 1.45, fontSize: 12),
                  )),
                ]),
              ),
            ],
          ),
        );
      });

  Widget _heroCopy(bool wide) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('CRICKET, CONNECTED.',
              style: TextStyle(color: _cyan, fontSize: 11,
                  letterSpacing: 2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Text('Every player. Every match.\nOne live workspace.',
              style: TextStyle(fontSize: wide ? 34 : 28,
                  height: 1.12, fontWeight: FontWeight.w900)),
          const SizedBox(height: 11),
          const Text('Bring your squad together, plan the next game and keep the score moving across devices.',
              style: TextStyle(color: Color(0xffc0d3df), height: 1.5)),
          const SizedBox(height: 18),
          Wrap(spacing: 10, runSpacing: 9, children: [
            FilledButton.icon(
              onPressed: () => setState(() => _selected = 1),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Go to matches'),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _selected = 3),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xff6ca6c7))),
              icon: const Icon(Icons.event_rounded),
              label: const Text('Plan an event'),
            ),
          ]),
        ],
      );

  Widget _toolkitTile(IconData icon, String title, String description, Color accent) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xff0d2038),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xff24445c)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(color: accent.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: accent, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(description, style: const TextStyle(color: Color(0xff9db3c0),
                fontSize: 12, height: 1.4)),
          ])),
        ]),
      );

  Widget _featureCard(String title, String subtitle, IconData icon, VoidCallback onTap) =>
      Material(
        color: const Color(0xff10243b),
        borderRadius: BorderRadius.circular(19),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xff254b67)),
            ),
            child: Row(children: [
              Container(
                width: 47, height: 47,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xff15517b), Color(0xff102d49)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: _cyan, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                  const SizedBox(height: 5),
                  Text(subtitle, style: const TextStyle(color: Color(0xff9db3c0),
                      fontSize: 11, height: 1.35)),
                ],
              )),
              const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xff6e9bb5), size: 15),
            ]),
          ),
        ),
      );

  Widget _profilePage() {
    if (!_cloudReady) {
      return const _AuthPanel(message: 'Cloud sign-in is not configured. Add the Supabase URL and publishable key as build-time secrets to enable player profiles.');
    }
    if (_user == null) return const _AuthPanel();
    return _ProfilePanel(user: _user!);
  }

  Widget _bottomNav() => NavigationBar(
        selectedIndex: _selected,
        onDestinationSelected: (value) => setState(() => _selected = value),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 66,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.sports_cricket_rounded), label: 'Matches'),
          NavigationDestination(icon: Icon(Icons.groups_rounded), label: 'Teams'),
          NavigationDestination(icon: Icon(Icons.event_available_rounded), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      );
}

class _AuthPanel extends StatefulWidget {
  const _AuthPanel({this.message});
  final String? message;

  @override
  State<_AuthPanel> createState() => _AuthPanelState();
}

class _AuthPanelState extends State<_AuthPanel> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  bool _register = false;

  Future<void> _submit() async {
    setState(() { _busy = true; _error = null; });
    try {
      final auth = Supabase.instance.client.auth;
      if (_register) {
        final response = await auth.signUp(email: _email.text.trim(), password: _password.text);
        if (response.session == null && mounted) {
          setState(() => _error = 'Check your email to confirm your account, then sign in.');
        }
      } else {
        await auth.signInWithPassword(email: _email.text.trim(), password: _password.text);
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Unable to connect. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.account_circle_rounded, color: _cyan, size: 48),
                    const SizedBox(height: 12),
                    Text(_register ? 'Create player account' : 'Sign in to CricketPro',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(widget.message ?? 'Use your CricketPro player account to connect your profile.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xff9db3c0))),
                    const SizedBox(height: 22),
                    TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
                    const SizedBox(height: 12),
                    TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy ? const CircularProgressIndicator() : Text(_register ? 'Create account' : 'Sign in'),
                    ),
                    TextButton(
                      onPressed: () => setState(() { _register = !_register; _error = null; }),
                      child: Text(_register ? 'Already registered? Sign in' : 'New player? Create an account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _ProfilePanel extends StatefulWidget {
  const _ProfilePanel({required this.user});
  final User user;

  @override
  State<_ProfilePanel> createState() => _ProfilePanelState();
}

class _ProfilePanelState extends State<_ProfilePanel> {
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _ground = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _notice;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final row = await Supabase.instance.client.from('profiles').select().eq('id', widget.user.id).maybeSingle();
      if (row != null) {
        _first.text = (row['first_name'] ?? '').toString();
        _last.text = (row['last_name'] ?? '').toString();
        _phone.text = (row['phone'] ?? '').toString();
        _ground.text = (row['preferred_ground'] ?? '').toString();
      }
    } catch (_) {
      _notice = 'Profile could not be loaded. You can still try saving your details.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() { _saving = true; _notice = null; });
    try {
      await Supabase.instance.client.from('profiles').upsert({
        'id': widget.user.id,
        'first_name': _first.text.trim(),
        'last_name': _last.text.trim(),
        'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        'preferred_ground': _ground.text.trim().isEmpty ? null : _ground.text.trim(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      if (mounted) setState(() => _notice = 'Player profile saved.');
    } catch (_) {
      if (mounted) setState(() => _notice = 'Could not save profile. Check your connection and Supabase policies.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() { _first.dispose(); _last.dispose(); _phone.dispose(); _ground.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      const Icon(Icons.person_pin_rounded, color: _cyan, size: 34),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Player profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
                      TextButton.icon(
                        onPressed: () async { await Supabase.instance.client.auth.signOut(); if (mounted) setState(() {}); },
                        icon: const Icon(Icons.logout_rounded), label: const Text('Sign out'),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(widget.user.email ?? '', style: const TextStyle(color: Color(0xff9db3c0))),
                    const SizedBox(height: 20),
                    if (_loading) const Center(child: CircularProgressIndicator()) else ...[
                      TextField(controller: _first, decoration: const InputDecoration(labelText: 'First name')),
                      const SizedBox(height: 12),
                      TextField(controller: _last, decoration: const InputDecoration(labelText: 'Last name')),
                      const SizedBox(height: 12),
                      TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone (optional)')),
                      const SizedBox(height: 12),
                      TextField(controller: _ground, decoration: const InputDecoration(labelText: 'Preferred ground (optional)')),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: const Icon(Icons.save_rounded),
                        label: Text(_saving ? 'Saving…' : 'Save profile'),
                      ),
                    ],
                    if (_notice != null) ...[
                      const SizedBox(height: 14),
                      Text(_notice!, style: const TextStyle(color: _cyan)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
