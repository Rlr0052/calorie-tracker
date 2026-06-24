class UserProfile {
  final int? age;
  final double? height;
  final double? weight;
  final String? gender; // 'male' або 'female'

  UserProfile({this.age, this.height, this.weight, this.gender});

  bool get isComplete =>
      age != null && height != null && weight != null && gender != null;

  double? get bmi {
    if (height == null || weight == null || height == 0) return null;
    final heightInMeters = height! / 100;
    return weight! / (heightInMeters * heightInMeters);
  }

  String? get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue == null) return null;

    if (bmiValue < 18.5) return 'Недостатня вага';
    if (bmiValue < 25) return 'Нормальна вага';
    if (bmiValue < 30) return 'Надмірна вага';
    return 'Ожиріння';
  }

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'height': height,
      'weight': weight,
      'gender': gender,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      age: json['age'] as int?,
      height: json['height'] != null
          ? (json['height'] as num).toDouble()
          : null,
      weight: json['weight'] != null
          ? (json['weight'] as num).toDouble()
          : null,
      gender: json['gender'] as String?,
    );
  }

  UserProfile copyWith({int? age, double? height, double? weight, String? gender}) {
    return UserProfile(
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      gender: gender ?? this.gender,
    );
  }
}
