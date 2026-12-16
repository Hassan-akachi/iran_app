import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iran_app/core/data_saver.dart';
import 'package:iran_app/core/offline.dart';

void main() {
  RequestOptions get(String path, [Map<String, dynamic>? q]) => RequestOptions(path: path, method: 'GET', queryParameters: q);

  test('only the main screens are kept, and only first pages', () {
    expect(OfflineCache.keyFor(get('/families')), '/families');
    expect(OfflineCache.keyFor(get('/families/f1/graph')), '/families/f1/graph');
    expect(OfflineCache.keyFor(get('/families/f1/calendar', {'to': '2027-01-01', 'from': '2026-12-01'})),
        '/families/f1/calendar?from=2026-12-01&to=2027-01-01'); // sorted: same key however it's built
    expect(OfflineCache.keyFor(get('/families/f1/memories', {'cursor': 'abc'})), isNull);
    expect(OfflineCache.keyFor(get('/families/f1/persons/p1/health')), isNull); // sensitive: never kept
    expect(OfflineCache.keyFor(RequestOptions(path: '/families', method: 'POST')), isNull);
  });

  test('oldest entries are dropped first to stay in budget', () {
    final drop = OfflineCache.evictions([
      (key: 'newest', size: 400),
      (key: 'middle', size: 400),
      (key: 'oldest', size: 400),
    ], 1000);
    expect(drop, ['oldest']);
  });

  test('data saver asks Cloudinary for small, compressed images', () {
    const url = 'https://res.cloudinary.com/demo/image/upload/v1/iran/families/f1/p.jpg';
    expect(DataSaver.lite(url, width: 44, saver: true),
        'https://res.cloudinary.com/demo/image/upload/f_auto,q_auto:eco,w_100/v1/iran/families/f1/p.jpg');
    expect(DataSaver.lite(url, width: 120, saver: false), contains('/upload/f_auto,q_auto,w_300/'));
    expect(DataSaver.lite('https://example.com/a.jpg', width: 44, saver: true), 'https://example.com/a.jpg');
  });

  test('data saver passes the size to protected media links', () {
    const link = 'https://api.example/api/v1/media/abc/thumb?e=1700000000&s=sig';
    expect(DataSaver.lite(link, width: 44, saver: true), '$link&w=100&eco=1');
    expect(DataSaver.lite(link, width: 96, saver: false), '$link&w=200');
  });
}
