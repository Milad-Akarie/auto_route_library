import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:auto_route_generator/src/builders/auto_route_builder.dart';
import 'package:test/test.dart';

void main() {
  group('calculateUpdatableHash', () {
    int hashOf(String source) {
      return AutoRouteBuilder().calculateUpdatableHash(
        parseString(content: source).unit,
      );
    }

    test('is non-zero for an annotated page with a constructor', () {
      final hash = hashOf('''
@RoutePage()
class HomePage {
  const HomePage({required this.id});
  final int id;
}
''');
      expect(hash, isNot(0));
    });

    test('changes when a constructor parameter is added', () {
      final before = hashOf('''
@RoutePage()
class HomePage {
  const HomePage({required this.id});
  final int id;
}
''');
      final after = hashOf('''
@RoutePage()
class HomePage {
  const HomePage({required this.id, required this.name});
  final int id;
  final String name;
}
''');
      expect(after, isNot(before));
    });

    test('is stable for unchanged source', () {
      const source = '''
@RoutePage()
class HomePage {
  const HomePage({required this.id});
  final int id;
}
''';
      expect(hashOf(source), hashOf(source));
    });
  });
}
