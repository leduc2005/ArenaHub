import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.displayName,
    super.favoriteSports = const [],
    super.favoriteTeams = const [],
    super.createdAt,
  });

  factory UserModel.fromJson(JsonMap json) => UserModel(
        id: '${json['id'] ?? ''}',
        email: '${json['email'] ?? ''}',
        displayName: '${json['displayName'] ?? ''}',
        favoriteSports: List<String>.from(json['favoriteSports'] as List? ?? const []),
        favoriteTeams: List<String>.from(json['favoriteTeams'] as List? ?? const []),
        createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
      );

  JsonMap toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'favoriteSports': favoriteSports,
        'favoriteTeams': favoriteTeams,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };
}
