import 'package:objectbox/objectbox.dart';

@Entity()
class TodoEntity {
  @Id()
  int id;

  String title;
  String description;

  @Property(type: PropertyType.date)
  DateTime? dueDate;

  bool completed;
  String? attachmentPath;
  double? latitude;
  double? longitude;

  TodoEntity({
    this.id = 0,
    required this.title,
    this.description = '',
    this.dueDate,
    this.completed = false,
    this.attachmentPath,
    this.latitude,
    this.longitude,
  });
}
