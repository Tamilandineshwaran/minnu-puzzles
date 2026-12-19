import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/models.dart';
import '../logic/rewards.dart';
import 'common.dart';
import 'theme.dart';

/// Grown-ups only: progress and reset, behind a sum children rarely know.
class ParentsScreen extends StatefulWidget {
  const ParentsScreen({super.key, this.random});
  final Random? random;
  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
  late final Random r = widget.random ?? Random();
  late final int a = 11 + r.nextInt(30), b = 12 + r.nextInt(30);
  final ctrl = TextEditingController();
  bool open = false;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _check() {
    if (int.tryParse(ctrl.text.trim()) == a + b) {
      setState(() => open = true);
    } else {
      ctrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(14), children: [
          const TopBar(title: Str.parents),
          const SizedBox(height: 12),
          Panel(
            child: open
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final w in World.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(children: [
                          Expanded(child: Text(s.t(Str.worlds[w]!), style: const TextStyle(fontWeight: FontWeight.w700))),
                          for (var l = 0; l < kLevels; l++) Padding(padding: const EdgeInsets.only(left: 6), child: StarsText(s.stars(w, l), size: 12)),
                        ]),
                      ),
                    const SizedBox(height: 8),
                    Text('${s.t(Str.daysPlayed)}: ${s.days.length} · ${s.t(Str.stickers)}: ${s.stickers.length} / ${kStickers.length} · ${s.t(Str.sprint)} ${s.t(Str.best)}: ${s.sprintBest}'),
                    const SizedBox(height: 12),
                    Text(s.t(Str.breakSetting), style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Wrap(spacing: 8, children: [
                      for (final m in const [0, 10, 15, 20])
                        ChoiceChip(
                          key: Key('break-$m'),
                          label: Text(m == 0 ? s.t(Str.off) : '$m ${s.t(Str.mins)}'),
                          selected: s.breakMins == m,
                          onSelected: (_) => s.setBreakMins(m),
                        ),
                    ]),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      key: const Key('read-aloud'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(s.t(Str.readAloud)),
                      value: s.readAloud,
                      onChanged: (_) => s.toggleReadAloud(),
                    ),
                    TextButton.icon(
                      key: const Key('replay-demos'),
                      onPressed: s.resetDemos,
                      icon: const Text('👆'),
                      label: Text(s.t(Str.replayDemos)),
                    ),
                    const SizedBox(height: 12),
                    Text(s.t(Str.privacy)),
                    const SizedBox(height: 12),
                    OutlinedButton(key: const Key('reset'), onPressed: s.resetProgress, child: Text(s.t(Str.reset))),
                  ])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${s.t(Str.gateQ)} $a + $b?', key: const Key('gate-q'), style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    Row(children: [
                      SizedBox(
                        width: 120,
                        child: TextField(
                          key: const Key('gate-answer'),
                          controller: ctrl,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 22),
                          textAlign: TextAlign.center,
                          onSubmitted: (_) => _check(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        key: const Key('gate-open'),
                        style: FilledButton.styleFrom(backgroundColor: kCoral),
                        onPressed: _check,
                        child: Text(s.t(Str.open)),
                      ),
                    ]),
                  ]),
          ),
        ]),
      ),
    );
  }
}
