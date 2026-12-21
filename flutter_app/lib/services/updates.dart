import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_update/in_app_update.dart';

/// Releases marked with an update priority of at least this (0 to 5) make the
/// app show Google Play's full-screen "Update now" screen, and the child can't
/// play until the update installs. Lower priorities never interrupt play.
/// Priority is set per release when it's uploaded with Play's publishing API
/// (see tool/set_update_priority.py); the Console screens can't set it.
const kForceUpdatePriority = 4;

/// True when Play reports a newer version that should be forced now.
bool shouldForceUpdate({required UpdateAvailability availability, required bool immediateAllowed, required int priority}) {
  // An immediate update the user already started (then left) must be resumed.
  if (availability == UpdateAvailability.developerTriggeredUpdateInProgress) return true;
  return availability == UpdateAvailability.updateAvailable && immediateAllowed && priority >= kForceUpdatePriority;
}

/// Checks Google Play for a forced update when the app starts and each time it
/// comes back to the front. Works only for copies installed from Google Play
/// and only online; anywhere else the check fails quietly and play goes on.
class ForcedUpdates with WidgetsBindingObserver {
  ForcedUpdates._();
  static final ForcedUpdates instance = ForcedUpdates._();
  bool _started = false, _checking = false;

  void start() {
    if (_started || kIsWeb || defaultTargetPlatform != TargetPlatform.android || !kReleaseMode) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    check();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  Future<void> check() async {
    if (_checking) return;
    _checking = true;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (shouldForceUpdate(
        availability: info.updateAvailability,
        immediateAllowed: info.immediateUpdateAllowed,
        priority: info.updatePriority,
      )) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (e) {
      // Not installed from Play, offline, or Play busy: keep playing.
      debugPrint('Update check skipped: $e');
    } finally {
      _checking = false;
    }
  }
}
