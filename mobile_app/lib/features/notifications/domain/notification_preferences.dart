class FollowedTeam {
  const FollowedTeam({required this.id, required this.name});

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory FollowedTeam.fromJson(Map<dynamic, dynamic> json) =>
      FollowedTeam(id: '${json['id'] ?? ''}', name: '${json['name'] ?? ''}');
}

class FollowedLeague {
  const FollowedLeague({required this.slug, required this.name});

  final String slug;
  final String name;

  Map<String, dynamic> toJson() => {'slug': slug, 'name': name};

  factory FollowedLeague.fromJson(Map<dynamic, dynamic> json) => FollowedLeague(
    slug: '${json['slug'] ?? ''}',
    name: '${json['name'] ?? ''}',
  );
}

class NotificationPreferences {
  const NotificationPreferences({
    this.teams = const [],
    this.leagues = const [],
    this.reminderMinutes = 30,
    this.matchReminder = true,
    this.matchStarted = true,
    this.goals = true,
    this.matchEnded = true,
    this.highlights = true,
    this.breakingNews = true,
  });

  final List<FollowedTeam> teams;
  final List<FollowedLeague> leagues;
  final int reminderMinutes;
  final bool matchReminder;
  final bool matchStarted;
  final bool goals;
  final bool matchEnded;
  final bool highlights;
  final bool breakingNews;

  bool followsTeam(String id) => teams.any((item) => item.id == id);
  bool followsLeague(String slug) => leagues.any((item) => item.slug == slug);

  NotificationPreferences copyWith({
    List<FollowedTeam>? teams,
    List<FollowedLeague>? leagues,
    int? reminderMinutes,
    bool? matchReminder,
    bool? matchStarted,
    bool? goals,
    bool? matchEnded,
    bool? highlights,
    bool? breakingNews,
  }) => NotificationPreferences(
    teams: teams ?? this.teams,
    leagues: leagues ?? this.leagues,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    matchReminder: matchReminder ?? this.matchReminder,
    matchStarted: matchStarted ?? this.matchStarted,
    goals: goals ?? this.goals,
    matchEnded: matchEnded ?? this.matchEnded,
    highlights: highlights ?? this.highlights,
    breakingNews: breakingNews ?? this.breakingNews,
  );

  Map<String, dynamic> toJson() => {
    'teams': teams.map((item) => item.toJson()).toList(),
    'leagues': leagues.map((item) => item.toJson()).toList(),
    'reminderMinutes': reminderMinutes,
    'matchReminder': matchReminder,
    'matchStarted': matchStarted,
    'goals': goals,
    'matchEnded': matchEnded,
    'highlights': highlights,
    'breakingNews': breakingNews,
  };

  factory NotificationPreferences.fromJson(Map<dynamic, dynamic> json) {
    final teams = (json['teams'] as List? ?? const [])
        .whereType<Map>()
        .map(FollowedTeam.fromJson)
        .toList();
    final leagues = (json['leagues'] as List? ?? const [])
        .whereType<Map>()
        .map(FollowedLeague.fromJson)
        .toList();
    return NotificationPreferences(
      teams: teams,
      leagues: leagues,
      reminderMinutes: json['reminderMinutes'] == 15 ? 15 : 30,
      matchReminder: json['matchReminder'] != false,
      matchStarted: json['matchStarted'] != false,
      goals: json['goals'] != false,
      matchEnded: json['matchEnded'] != false,
      highlights: json['highlights'] != false,
      breakingNews: json['breakingNews'] != false,
    );
  }
}
