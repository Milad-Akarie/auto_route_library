import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test("PageRouteInfo equality test", () {
    expect(
      const PageRouteInfo(
            'Name',
            rawPathParams: {'foo': 'baz'},
            rawQueryParams: {'foo': 'bar'},
            args: 'Args',
            initialChildren: [
              PageRouteInfo('sub'),
            ],
          ) ==
          const PageRouteInfo(
            'Name',
            rawPathParams: {'foo': 'baz'},
            rawQueryParams: {'foo': 'bar'},
            args: 'Args',
            initialChildren: [PageRouteInfo('sub')],
          ),
      true,
    );
  });

  test("Calling PageRouteInfo.fromRedirect on an redirected instance should return true", () {
    expect(const PageRouteInfo('Name', redirectedFrom: '/redirect').fromRedirect, true);
  });

  test("Calling PageRouteInfo.pathParams should return Parameters instance with rawPathParams", () {
    expect(const PageRouteInfo('Name', rawPathParams: {'foo': 'bar'}).pathParams, const Parameters({'foo': 'bar'}));
  });

  test("Calling PageRouteInfo.queryParams should return Parameters instance with rawQueryParams", () {
    expect(const PageRouteInfo('Name', rawQueryParams: {'foo': 'bar'}).queryParams, const Parameters({'foo': 'bar'}));
  });

  test("Calling PageRouteInfo.copyWith with no params should return identically instance", () {
    const instance = PageRouteInfo('Name', redirectedFrom: '/redirect');
    expect(instance.copyWith() == instance, true);
  });

  group('PageRouteInfo.expandPath', () {
    test('expands a single path-parameter', () {
      expect(PageRouteInfo.expandPath('/products/:id', {'id': '5'}), '/products/5');
    });

    test('returns the template unchanged when params is empty', () {
      expect(PageRouteInfo.expandPath('/products/:id', const {}), '/products/:id');
    });

    test('leaves unknown parameter tokens untouched', () {
      expect(PageRouteInfo.expandPath('/x/:missing', {'id': '5'}), '/x/:missing');
    });

    test('expands a parameter whose name is a prefix of another parameter name', () {
      // ':categoryId' must not be partially matched by the ':category' key.
      expect(
        PageRouteInfo.expandPath(
          '/p/:category/:categoryId',
          {'category': 'books', 'categoryId': '7'},
        ),
        '/p/books/7',
      );
    });

    test('expands prefix-overlapping parameters regardless of map order', () {
      expect(PageRouteInfo.expandPath('/users/:id2', {'id': '1', 'id2': '2'}), '/users/2');
      expect(PageRouteInfo.expandPath('/u/:id/:id2', {'id': '1', 'id2': '2'}), '/u/1/2');
    });
  });

  test("Calling PageRouteInfo.flattened should return list of flattened children", () {
    expect(
        const PageRouteInfo(
          'Name',
          initialChildren: [
            PageRouteInfo(
              'Sub1',
              initialChildren: [
                PageRouteInfo('Sub2'),
              ],
            ),
          ],
        ).flattened,
        const [
          PageRouteInfo(
            'Name',
            initialChildren: [
              PageRouteInfo(
                'Sub1',
                initialChildren: [
                  PageRouteInfo('Sub2'),
                ],
              ),
            ],
          ),
          PageRouteInfo(
            'Sub1',
            initialChildren: [
              PageRouteInfo('Sub2'),
            ],
          ),
          PageRouteInfo('Sub2'),
        ]);
  });
}
