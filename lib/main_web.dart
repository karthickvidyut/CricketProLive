import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  Widget _brand() => Row(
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
          const SizedBox(width: 11),
          const Expanded(
            child: Text('CricketPro\nLive',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, height: 1.05)),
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
        height: 76,
        padding: EdgeInsets.symmetric(horizontal: wide ? 28 : 16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xff1d394e))),
        ),
        child: Row(
          children: [
            if (!wide) _brand() else Text(_sections[_selected].$1,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                  Text(_user == null ? 'Not signed in' : 'Cloud connected',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              backgroundColor: const Color(0xff174b70),
              child: Text(_user?.email?.substring(0, 1).toUpperCase() ?? 'P',
                  style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      );

  Widget _page() {
    if (_selected == 4) {
      return _profilePage();
    }
    if (_selected == 1) {
      return _modulePage(
      'Match centre',
      'Your match workspace will appear here once match and innings sync is enabled for web.',
      Icons.sports_cricket_rounded,
      ['Live scoreboards', 'Ball-by-ball timeline', 'Match summaries'],
      );
    }
    if (_selected == 2) {
      return _modulePage(
      'Teams & players',
      'Sign in to manage your permanent player profile. Team roster management is being prepared for web.',
      Icons.groups_rounded,
      ['Player directory', 'Team rosters', 'Player availability'],
      );
    }
    if (_selected == 3) {
      return _modulePage(
      'Events',
      'Event creation, invitations and voting are part of the next web integration stage.',
      Icons.event_available_rounded,
      ['Create an event', 'Invite players', 'YES / NO voting'],
      );
    }
    return _overview();
  }

  Widget _overview() => LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 30 : 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(wide ? 30 : 22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xff123b60), Color(0xff0d2038), Color(0xff10223a)],
                  ),
                  border: Border.all(color: const Color(0xff28628a)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CRICKET, CONNECTED.',
                        style: TextStyle(color: _cyan, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    Text('Your game.\nOne live workspace.',
                        style: TextStyle(fontSize: wide ? 38 : 30, height: 1.08, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    const Text('A responsive CricketPro Live web foundation, designed to complement the Android and iPhone app.',
                        style: TextStyle(color: Color(0xffc0d3df), height: 1.5)),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => setState(() => _selected = 4),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: Text(_user == null ? 'Connect your player profile' : 'View player profile'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text('YOUR CRICKET WORKSPACE',
                  style: TextStyle(color: Color(0xff8ba8ba), fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: wide ? 3 : 1,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: wide ? 1.45 : 2.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _featureCard('Match centre', 'Scoreboard and match workspace', Icons.sports_cricket_rounded, () => setState(() => _selected = 1)),
                  _featureCard('Teams & players', 'Player profiles and team rosters', Icons.groups_rounded, () => setState(() => _selected = 2)),
                  _featureCard('Events & voting', 'Organise games and player availability', Icons.event_available_rounded, () => setState(() => _selected = 3)),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Icon(Icons.info_outline_rounded, color: _cyan),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text('Web foundation status: account connection and responsive navigation are included. Full scoring, camera/DRS and offline local-network features remain in the mobile app until their web-compatible services are implemented.',
                            style: TextStyle(color: Color(0xffb9cbd6), height: 1.45)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      });

  Widget _featureCard(String title, String subtitle, IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: _cyan, size: 27),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(color: Color(0xff9db3c0), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  Widget _modulePage(String title, String description, IconData icon, List<String> features) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: _cyan, size: 36),
                    const SizedBox(height: 18),
                    Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    Text(description, style: const TextStyle(color: Color(0xffb9cbd6), height: 1.5)),
                    const SizedBox(height: 20),
                    ...features.map((item) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.radio_button_checked, color: _cyan, size: 17),
                      title: Text(item),
                    )),
                  ],
                ),
              ),
            ),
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
        destinations: _sections.map((s) => NavigationDestination(icon: Icon(s.$2), label: s.$1)).toList(),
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
