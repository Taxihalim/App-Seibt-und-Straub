class Account {
  Account({
    required this.id,
    required this.displayName,
    required this.isDefault,
  });

  final String id;
  final String displayName;
  final bool isDefault;

  Account copyWith({String? displayName, bool? isDefault}) {
    return Account(
      id: id,
      displayName: displayName ?? this.displayName,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'isDefault': isDefault,
    };
  }

  static Account fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
