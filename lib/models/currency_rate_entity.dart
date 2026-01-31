import 'package:objectbox/objectbox.dart';

@Entity()
class CurrencyRateEntity {
  CurrencyRateEntity({
    this.id = 0,
    required this.base,
    required this.ratesJson,
    required this.updatedAt,
  });

  @Id()
  int id;

  String base;
  String ratesJson;

  @Property(type: PropertyType.date)
  DateTime updatedAt;
}
