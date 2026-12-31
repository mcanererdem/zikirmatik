import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/services/counter_logic.dart';

void main() {
  test('overlapping counter writes cannot drop increments', () async {
    var stored = 0;
    final futures = <Future<int>>[];

    for (var i = 0; i < 40; i++) {
      futures.add(CounterLogic.enqueueWrite(() async {
        final current = stored;
        await Future<void>.delayed(Duration.zero);
        stored = current + 1;
        return stored;
      }));
    }

    final results = await Future.wait(futures);
    expect(stored, 40);
    expect(results.last, 40);
    expect(results, List<int>.generate(40, (i) => i + 1));
  });
}
