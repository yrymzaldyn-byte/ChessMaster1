class PlayerProfiles {
  const PlayerProfiles({
    this.whiteName = '',
    this.blackName = '',
  });

  final String whiteName;
  final String blackName;

  String displayName(bool isWhite, String fallback) {
    final name = (isWhite ? whiteName : blackName).trim();
    return name.isEmpty ? fallback : name;
  }

  PlayerProfiles copyWith({
    String? whiteName,
    String? blackName,
  }) {
    return PlayerProfiles(
      whiteName: whiteName ?? this.whiteName,
      blackName: blackName ?? this.blackName,
    );
  }
}
