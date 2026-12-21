class ProfileEntry {
  int? id;
  String name;
  String gender;
  int age;
  double height;
  double weight;

  ProfileEntry({
    this.id,
    required this.name,
    required this.gender,
    required this.age,
    required this.height,
    required this.weight,
  });

  ProfileEntry.fromMap(Map<String, dynamic> map)
      : id = map["id"],
        name = map["name"],
        gender = map["gender"],
        age = map["age"],
        height = map["height"],
        weight = map["weight"];

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'gender': gender,
      'age': age,
      'height': height,
      'weight': weight,
    };
  }

  @override
  String toString() {
    return 'ProfileEntry{'
        'id: $id, '
        'name: $name, '
        'gender: $gender, '
        'age: $age,'
        'height: $height,'
        'weight: $weight'
        '}';
  }
}
