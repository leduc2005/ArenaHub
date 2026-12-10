import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../domain/entities/user_entity.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_bottom_sheet.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, this.editing = false});
  final bool editing;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const int _maxTeams = 20;

  late final Set<String> _sports;
  late final Set<String> _teams;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<TeamSuggestionEntity> _suggestions = const [];
  bool _searching = false;
  int _searchSeq = 0;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _sports = auth.favoriteSports.toSet();
    _teams = auth.favoriteTeams.toSet();
    unawaited(_loadSuggestions(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSuggestions(String query) async {
    final seq = ++_searchSeq;
    setState(() => _searching = true);
    final results =
        await context.read<AuthProvider>().searchTeams(query: query);
    if (!mounted || seq != _searchSeq) return;
    setState(() {
      _suggestions = results;
      _searching = false;
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (mounted) unawaited(_loadSuggestions(value));
    });
  }

  void _toggleTeam(String rawName) {
    final name = rawName.trim();
    if (name.isEmpty) return;
    if (_teams.contains(name)) {
      setState(() => _teams.remove(name));
      return;
    }
    if (_teams.length >= _maxTeams) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn có thể chọn tối đa $_maxTeams đội yêu thích.'),
        ),
      );
      return;
    }
    setState(() => _teams.add(name));
  }

  void _addCustomTeam(String rawName) {
    final name = rawName.trim();
    if (name.length < 2) return;
    _toggleTeam(name);
    _searchController.clear();
    unawaited(_loadSuggestions(''));
  }

  Future<void> _finish() async {
    final error = await context.read<AuthProvider>().savePreferences(
          sports: _sports.toList(),
          teams: _teams.toList(),
        );
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
    if (widget.editing) {
      context.pop();
    } else {
      context.go('/news');
    }
  }

  String _gameLabel(TeamSuggestionEntity item) {
    if (item.sport == 'Football') return 'Bóng đá';
    return switch (item.game) {
      'Valorant' => 'Valorant',
      'AoV' => 'Liên Quân',
      _ => 'LMHT',
    };
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;
    final colors = Theme.of(context).colorScheme;
    final query = _searchController.text.trim();
    final hasQuery = query.isNotEmpty;

    final visibleSuggestions = _suggestions.where((item) {
      if (hasQuery || _sports.isEmpty) return true;
      return _sports.contains(item.sport);
    }).toList();

    final exactMatchExists = hasQuery &&
        visibleSuggestions.any(
          (item) => item.name.toLowerCase() == query.toLowerCase(),
        );

    return Scaffold(
      appBar: widget.editing ? AppBar(title: const Text('Sở thích')) : null,
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 540,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (!widget.editing) ...[
                const SizedBox(height: 16),
                const ArenaMark(size: 60),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'ArenaHub',
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Tin nóng, Video Highlight, Tỷ số & Live Match trong một chạm',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedColor(context)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              Text(
                'Bạn quan tâm đến bộ môn nào?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (id, label, subtitle, icon, color) in [
                      (
                        'Football',
                        'Bóng đá',
                        'Quốc tế · Việt Nam',
                        Icons.sports_soccer,
                        colors.primary,
                      ),
                      (
                        'Esports',
                        'Esports',
                        'LMHT · Val · LQ',
                        Icons.sports_esports_outlined,
                        AppColors.indigo,
                      ),
                    ])
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: id == 'Football' ? 10 : 0,
                          ),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: _sports.contains(id)
                                    ? color
                                    : mutedColor(context),
                                width: _sports.contains(id) ? 2 : 1,
                              ),
                              foregroundColor:
                                  _sports.contains(id) ? color : null,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => setState(() {
                              if (!_sports.add(id)) _sports.remove(id);
                            }),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(icon, size: 30),
                                const SizedBox(height: 8),
                                Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  subtitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: _sports.contains(id)
                                        ? color.withValues(alpha: 0.85)
                                        : mutedColor(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Đội yêu thích',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Text(
                    '${_teams.length}/$_maxTeams',
                    style: TextStyle(
                      color: mutedColor(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_teams.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final team in _teams)
                      InputChip(
                        label: Text(
                          team,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        selected: true,
                        onDeleted: () => setState(() => _teams.remove(team)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: (value) {
                  if (value.trim().length >= 2 && visibleSuggestions.isEmpty) {
                    _addCustomTeam(value);
                  }
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Tìm CLB hoặc đội Esports…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: hasQuery
                      ? IconButton(
                          tooltip: 'Xóa tìm kiếm',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            unawaited(_loadSuggestions(''));
                            setState(() {});
                          },
                        )
                      : _searching
                          ? const Padding(
                              padding: EdgeInsets.all(14),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : null,
                ),
              ),
              const SizedBox(height: 10),
              if (hasQuery) ...[
                if (!exactMatchExists && query.length >= 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Panel(
                      onTap: () => _addCustomTeam(query),
                      child: Row(
                        children: [
                          Icon(
                            Icons.add_circle_outline_rounded,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Thêm "$query" vào đội yêu thích',
                              style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (visibleSuggestions.isNotEmpty)
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (int i = 0;
                            i < visibleSuggestions.length && i < 10;
                            i++) ...[
                          if (i > 0)
                            Divider(
                              height: 1,
                              color: colors.outlineVariant,
                            ),
                          Builder(
                            builder: (context) {
                              final item = visibleSuggestions[i];
                              final selected = _teams.contains(item.name);
                              final isEsports = item.sport == 'Esports';
                              return ListTile(
                                dense: true,
                                onTap: () => _toggleTeam(item.name),
                                title: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  [
                                    _gameLabel(item),
                                    if (item.league.isNotEmpty) item.league,
                                  ].join(' · '),
                                  style: TextStyle(
                                    color: isEsports
                                        ? AppColors.indigo
                                        : mutedColor(context),
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.add_circle_outline_rounded,
                                  color: selected
                                      ? colors.primary
                                      : mutedColor(context),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  )
                else if (!_searching)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Không thấy gợi ý khớp, bạn có thể bấm nút phía trên để thêm trực tiếp.',
                      style: TextStyle(
                        color: mutedColor(context),
                        fontSize: 13,
                      ),
                    ),
                  ),
              ] else ...[
                Text(
                  'Gợi ý phổ biến (hoặc gõ tìm bất kỳ đội nào)',
                  style: TextStyle(
                    color: mutedColor(context),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in visibleSuggestions.take(18))
                      FilterChip(
                        label: Text(item.name),
                        selected: _teams.contains(item.name),
                        onSelected: (_) => _toggleTeam(item.name),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _finish,
                child: Text(
                  widget.editing ? 'Lưu sở thích' : 'Bắt đầu khám phá',
                ),
              ),
              if (!widget.editing && !isLoggedIn) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => showAuthBottomSheet(context),
                  child: const Text('Đăng nhập / Đăng ký tài khoản'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
