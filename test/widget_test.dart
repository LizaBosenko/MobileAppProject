// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobileapp/models/todo_dto.dart';

void main() {
  test('TodoDto parses JSON', () {
    final json = {
      'id': 1,
      'userId': 7,
      'title': 'Check localization',
      'completed': false,
    };

    final dto = TodoDto.fromJson(json);

    expect(dto.id, 1);
    expect(dto.userId, 7);
    expect(dto.title, 'Check localization');
    expect(dto.completed, isFalse);
  });
}
