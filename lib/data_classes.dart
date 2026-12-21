class FoodDiaryEntry {
  int? id;
  String imagePath;
  String foodName;
  double calories;
  DateTime entryDateTime;
  String comment;

  FoodDiaryEntry({
    this.id,
    required this.imagePath,
    required this.foodName,
    required this.calories,
    required this.entryDateTime,
    required this.comment,
  });

  FoodDiaryEntry.fromMap(Map<String, dynamic> map)
      : id = map["id"],
        imagePath = map["imagePath"],
        foodName = map["foodName"],
        calories = map["calories"],
        entryDateTime = DateTime.parse(map["entryDateTime"]),
        comment = map["comment"];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imagePath': imagePath,
      'foodName': foodName,
      'calories': calories,
      'entryDateTime': entryDateTime.toIso8601String(),
      'comment': comment,
    };
  }

  @override
  String toString() {
    return 'FoodDiaryEntry{'
        'id: $id, '
        'imagePath: $imagePath, '
        'foodName: $foodName, '
        'calories: $calories,'
        'entryDateTime: $entryDateTime,'
        'comment: $comment'
        '}';
  }
}
