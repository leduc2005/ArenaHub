import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../providers/notification_provider.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final prefs = provider.preferences;
    return Scaffold(
      appBar: AppBar(title: const Text('Theo dõi & thông báo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đang theo dõi',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (!provider.hasFollows)
                  Text(
                    'Chưa có đội hoặc giải đấu. Hãy nhấn Theo dõi ở trang đội hay bảng xếp hạng.',
                    style: TextStyle(color: mutedColor(context)),
                  ),
                if (prefs.teams.isNotEmpty) ...[
                  const Text(
                    'Đội bóng',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Wrap(
                    spacing: 8,
                    children: prefs.teams
                        .map((item) => Chip(label: Text(item.name)))
                        .toList(),
                  ),
                ],
                if (prefs.leagues.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Giải đấu',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Wrap(
                    spacing: 8,
                    children: prefs.leagues
                        .map((item) => Chip(label: Text(item.name)))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Thông báo trận đấu',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.alarm_outlined),
                  title: const Text('Nhắc trước trận'),
                  subtitle: Text('Trước ${prefs.reminderMinutes} phút'),
                  value: prefs.matchReminder,
                  onChanged: (value) => provider.setType('reminder', value),
                ),
                if (prefs.matchReminder)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 15, label: Text('15 phút')),
                        ButtonSegment(value: 30, label: Text('30 phút')),
                      ],
                      selected: {prefs.reminderMinutes},
                      onSelectionChanged: (value) =>
                          provider.setReminderMinutes(value.first),
                    ),
                  ),
                _NotificationSwitch(
                  icon: Icons.sports_soccer,
                  title: 'Trận bắt đầu',
                  value: prefs.matchStarted,
                  onChanged: (value) => provider.setType('started', value),
                ),
                _NotificationSwitch(
                  icon: Icons.notifications_active_outlined,
                  title: 'Có bàn thắng',
                  value: prefs.goals,
                  onChanged: (value) => provider.setType('goals', value),
                ),
                _NotificationSwitch(
                  icon: Icons.flag_outlined,
                  title: 'Kết thúc trận',
                  value: prefs.matchEnded,
                  onChanged: (value) => provider.setType('ended', value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Nội dung mới', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _NotificationSwitch(
                  icon: Icons.play_circle_outline,
                  title: 'Highlight mới',
                  value: prefs.highlights,
                  onChanged: (value) => provider.setType('highlights', value),
                ),
                _NotificationSwitch(
                  icon: Icons.newspaper_outlined,
                  title: 'Tin nóng liên quan',
                  value: prefs.breakingNews,
                  onChanged: (value) => provider.setType('news', value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Khi nhấn thông báo, ArenaHub sẽ mở thẳng trận đấu, highlight hoặc bài viết liên quan.',
            style: TextStyle(color: mutedColor(context), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NotificationSwitch extends StatelessWidget {
  const _NotificationSwitch({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    secondary: Icon(icon),
    title: Text(title),
    value: value,
    onChanged: onChanged,
  );
}
