import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/arena_api.dart';
import '../../core/presentation/ui.dart';

Future<void> showAuth(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _AuthForm(),
);

class _AuthForm extends StatefulWidget {
  const _AuthForm();
  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  final email = TextEditingController();
  final name = TextEditingController();
  final password = TextEditingController();
  bool register = false;
  bool pending = false;
  String? message;

  Future<void> submit() async {
    setState(() {
      pending = true;
      message = null;
    });
    try {
      await context.read<ArenaStore>().authenticate(register, {
        'email': email.text,
        'password': password.text,
        if (register) 'displayName': name.text,
      });
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          message = errorMessage(error);
          pending = false;
        });
      }
    }
  }

  @override
  void dispose() {
    email.dispose();
    name.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            register ? 'Tạo tài khoản' : 'Đăng nhập',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 20),
          if (register) ...[
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Tên hiển thị'),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mật khẩu'),
            onSubmitted: (_) {
              if (!pending) submit();
            },
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                message!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: pending ? null : submit,
            child: Text(
              pending
                  ? 'Đang xử lý…'
                  : register
                  ? 'Đăng ký'
                  : 'Đăng nhập',
            ),
          ),
          TextButton(
            onPressed: pending
                ? null
                : () => setState(() {
                    register = !register;
                    message = null;
                  }),
            child: Text(
              register ? 'Đã có tài khoản? Đăng nhập' : 'Tạo tài khoản mới',
            ),
          ),
        ],
      ),
    ),
  );
}

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key, this.editing = false});
  final bool editing;
  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  late final Set<String> sports;
  late final Set<String> teams;
  @override
  void initState() {
    super.initState();
    final store = context.read<ArenaStore>();
    sports = store.sports.toSet();
    teams = store.teams.toSet();
  }

  Future<void> finish() async {
    try {
      await context.read<ArenaStore>().preferences(
        sports.toList(),
        teams.toList(),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(error))));
      }
    }
    if (mounted && widget.editing) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.editing ? AppBar(title: const Text('Sở thích')) : null,
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (!widget.editing) ...[
                const SizedBox(height: 30),
                const ArenaMark(size: 54),
                const Center(
                  child: Text(
                    'ArenaHub',
                    style: TextStyle(fontSize: 37, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Nhịp đập Thể thao & Esports',
                    style: TextStyle(color: muted(context)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
              Text(
                'Bạn quan tâm đến bộ môn nào?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (id, label, icon, color) in [
                    (
                      'Football',
                      'Bóng đá',
                      Icons.sports_soccer,
                      Theme.of(context).colorScheme.primary,
                    ),
                    (
                      'Esports',
                      'Esports · LoL',
                      Icons.sports_esports_outlined,
                      indigo,
                    ),
                  ])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: id == 'Football' ? 8 : 0,
                        ),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: sports.contains(id)
                                  ? color
                                  : muted(context),
                            ),
                            foregroundColor: sports.contains(id) ? color : null,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                          onPressed: () => setState(() {
                            if (!sports.add(id)) sports.remove(id);
                          }),
                          child: Column(
                            children: [
                              Icon(icon, size: 30),
                              const SizedBox(height: 8),
                              Text(label),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Đội yêu thích',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final team in [
                    'Real Madrid',
                    'Barcelona',
                    'Man City',
                    'Arsenal',
                    'T1',
                    'Gen.G',
                    'G2',
                    'Fnatic',
                  ])
                    FilterChip(
                      label: Text(team),
                      selected: teams.contains(team),
                      onSelected: (value) => setState(() {
                        value ? teams.add(team) : teams.remove(team);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: finish,
                child: Text(
                  widget.editing ? 'Lưu sở thích' : 'Bắt đầu khám phá',
                ),
              ),
              if (!widget.editing && context.watch<ArenaStore>().user == null)
                TextButton(
                  onPressed: () => showAuth(context),
                  child: const Text('Đăng nhập / Đăng ký'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
