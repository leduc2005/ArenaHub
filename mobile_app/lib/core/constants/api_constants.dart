import 'package:flutter/foundation.dart';

String get serverUrl {
  const configured = String.fromEnvironment('API_BASE_URL');
  if (kIsWeb && configured == 'same-origin') return Uri.base.origin;
  if (configured.isNotEmpty) return configured.replaceAll(RegExp(r'/+$'), '');
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:3000'
      : 'http://localhost:3000';
}

final DateTime archiveStartDate = DateTime(arenaTodayDate().year, 1, 1);

DateTime currentSeasonEndDate([DateTime? now]) {
  final date = now ?? DateTime.now();
  final seasonStartYear = date.month >= 7 ? date.year : date.year - 1;
  return DateTime(seasonStartYear + 1, 6, 30);
}

DateTime arenaTodayDate() {
  final vn = DateTime.now().toUtc().add(const Duration(hours: 7));
  return DateTime(vn.year, vn.month, vn.day);
}

String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String formatShortViDate(DateTime date, {bool includeYear = false}) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return includeYear ? '$d/$m/${date.year}' : '$d/$m';
}

String formatViDayHeader(String isoDate) {
  final parsed = DateTime.tryParse(isoDate);
  if (parsed == null) return isoDate;
  const weekdays = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];
  final today = arenaTodayDate();
  final dayStr = formatShortViDate(
    parsed,
    includeYear: parsed.year != today.year,
  );
  if (parsed.year == today.year &&
      parsed.month == today.month &&
      parsed.day == today.day) {
    return 'Hôm nay · $dayStr';
  }
  return '${weekdays[parsed.weekday - 1]}, $dayStr';
}

String arenaDay([int offset = 0]) {
  final date = DateTime.now().toUtc().add(Duration(hours: 7, days: offset));
  return date.toIso8601String().substring(0, 10);
}

String arenaTime(Object? raw) {
  final date = DateTime.tryParse('$raw')?.toUtc().add(const Duration(hours: 7));
  if (date == null) return '—';
  return date.toIso8601String().substring(11, 16);
}

String arenaDateKey(Object? raw) {
  final date = DateTime.tryParse('$raw')?.toUtc().add(const Duration(hours: 7));
  if (date == null) return '';
  return date.toIso8601String().substring(0, 10);
}

String arenaDateTime(Object? raw) {
  final date = DateTime.tryParse('$raw')?.toUtc().add(const Duration(hours: 7));
  if (date == null) return '—';
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '$d/$m · $hh:$mm';
}
