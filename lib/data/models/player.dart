import 'package:equatable/equatable.dart';

class Player extends Equatable {
  const Player({
    required this.id,
    required this.name,
    this.nickname,
    this.hand,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? nickname;
  final String? hand;
  final DateTime createdAt;

  String get displayName => nickname?.isNotEmpty == true ? ' ()' : name;

  Player copyWith({
    String? id,
    String? name,
    String? nickname,
    String? hand,
    DateTime? createdAt,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      hand: hand ?? this.hand,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nickname': nickname,
      'hand': hand,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] as String,
      name: json['name'] as String,
      nickname: json['nickname'] as String?,
      hand: json['hand'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, name, nickname, hand, createdAt];
}
