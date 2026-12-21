import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:minnu_puzzles/services/updates.dart';

void main() {
  test('only high-priority releases force an update', () {
    bool f(UpdateAvailability a, bool allowed, int p) => shouldForceUpdate(availability: a, immediateAllowed: allowed, priority: p);
    expect(f(UpdateAvailability.updateAvailable, true, 5), isTrue);
    expect(f(UpdateAvailability.updateAvailable, true, 4), isTrue);
    expect(f(UpdateAvailability.updateAvailable, true, 3), isFalse);
    expect(f(UpdateAvailability.updateAvailable, true, 0), isFalse);
    expect(f(UpdateAvailability.updateAvailable, false, 5), isFalse);
    expect(f(UpdateAvailability.updateNotAvailable, true, 5), isFalse);
    expect(f(UpdateAvailability.unknown, true, 5), isFalse);
    // an update the child started and left is resumed
    expect(f(UpdateAvailability.developerTriggeredUpdateInProgress, false, 0), isTrue);
  });
}
