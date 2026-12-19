import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/models.dart';
import 'common.dart';
import 'play_screen.dart';
import 'theme.dart';

class WorldsScreen extends StatelessWidget {
  const WorldsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(14), children: [
          const TopBar(title: Str.pick),
          const SizedBox(height: 8),
          for (final w in World.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Panel(
                padding: EdgeInsets.zero,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: worldColor(w),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.t(Str.worlds[w]!), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: worldColor(w))),
                  Text(s.t2(Str.worlds[w]!), style: TextStyle(fontSize: 14, color: cs.onSurface.withValues(alpha: .65))),
                  const SizedBox(height: 8),
                  Row(children: [
                    for (var l = 0; l < 3; l++) ...[
                      if (l > 0) const SizedBox(width: 6),
                      Expanded(
                        child: OutlinedButton(
                          key: Key('level-${w.name}-$l'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 64),
                            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            side: BorderSide(color: cs.outlineVariant, width: 2),
                            backgroundColor: cs.surfaceContainerHighest,
                          ),
                          onPressed: s.unlocked(w, l)
                              ? () => Navigator.of(context)
                                  .push(MaterialPageRoute(builder: (_) => PlayScreen(world: w, level: l)))
                              : null,
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Text(s.t(Str.levels[l]), style: const TextStyle(fontWeight: FontWeight.w800)),
                            s.unlocked(w, l) ? StarsText(s.stars(w, l)) : Text('🔒', semanticsLabel: s.t(Str.locked)),
                            Text(Str.ages[l], style: const TextStyle(fontSize: 12)),
                          ]),
                        ),
                      ),
                    ],
                  ]),
                    ]),
                  ),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}
