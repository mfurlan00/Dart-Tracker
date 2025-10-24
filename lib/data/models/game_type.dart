enum GameType {
  x301,
  x501,
  cricket,
}

extension GameTypeX on GameType {
  String get label {
    switch (this) {
      case GameType.x301:
        return '301';
      case GameType.x501:
        return '501';
      case GameType.cricket:
        return 'Cricket';
    }
  }

  int get defaultStartingScore {
    switch (this) {
      case GameType.x301:
        return 301;
      case GameType.x501:
        return 501;
      case GameType.cricket:
        return 0;
    }
  }

  String get chipLabel => label;

  String toJson() => name;

  static GameType fromJson(String value) {
    switch (value) {
      case 'x301':
      case '301':
        return GameType.x301;
      case 'x501':
      case '501':
        return GameType.x501;
      case 'cricket':
      case 'Cricket':
        return GameType.cricket;
      default:
        return GameType.x501;
    }
  }
}
