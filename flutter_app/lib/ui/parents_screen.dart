import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/models.dart';
import '../logic/rewards.dart';
import '../services/ad_free.dart';
import '../services/links.dart';
import 'common.dart';
import 'scenery.dart';
import 'theme.dart';
import 'voice.dart';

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
  bool voiceMissing = false;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void _check() {
    if (int.tryParse(ctrl.text.trim()) == a + b) {
      setState(() => open = true);
      _checkVoice();
    } else {
      ctrl.clear();
    }
  }

  Future<void> _checkVoice() async {
    final ok = await Voice.available(english: AppScope.of(context).english);
    if (mounted) setState(() => voiceMissing = !ok);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return PaperBackground(child: Scaffold(
      backgroundColor: Colors.transparent,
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
                    const ProgressView(),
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
                      subtitle: voiceMissing ? Text(s.t(Str.noVoiceFix), key: const Key('voice-missing')) : null,
                      value: s.readAloud,
                      onChanged: (_) => s.toggleReadAloud(),
                    ),
                    SwitchListTile(
                      key: const Key('tamil-num'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(s.t(Str.tamilNum)),
                      subtitle: Text(s.t(Str.tamilNumNote)),
                      value: s.tamilNum,
                      onChanged: s.setTamilNum,
                    ),
                    Text(s.t(Str.festTitle), style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      for (final (k, label) in Str.festOptions)
                        ChoiceChip(key: Key('fest-$k'), label: Text(s.t(label)), selected: s.fest == k, onSelected: (_) => s.setFest(k)),
                    ]),
                    TextButton.icon(
                      key: const Key('replay-demos'),
                      onPressed: s.resetDemos,
                      icon: const Text('👆'),
                      label: Text(s.t(Str.replayDemos)),
                    ),
                    const SizedBox(height: 12),
                    const RemoveAdsCard(),
                    const SizedBox(height: 12),
                    Text(s.t(Str.privacy)),
                    TextButton.icon(
                      key: const Key('privacy-link'),
                      onPressed: openPrivacyPolicy,
                      icon: const Icon(Icons.open_in_new),
                      label: Text(s.t(Str.privacyLink)),
                    ),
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
                        onPressed: _check,
                        child: Text(s.t(Str.open)),
                      ),
                    ]),
                  ]),
          ),
        ]),
      ),
    ));
  }
}

/// This week's play and the skill behind each world, for parents.
class ProgressView extends StatelessWidget {
  const ProgressView({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final wk = s.week;
    final most = wk.days.fold(1, (a, d) => max(a, d.solved));
    int score(World w) => [for (var l = 0; l < kLevels; l++) s.stars(w, l)].fold(0, (a, b) => a + b);
    final played = World.values.where((w) => score(w) > 0).toList()..sort((a, b) => score(b) - score(a));
    final strong = played.isEmpty ? null : played.first;
    final next = (World.values.where((w) => w != strong).toList()..sort((a, b) => score(a) - score(b))).first;
    Widget stat(String key, int n, Bi label) => Expanded(
          child: Container(
            key: Key(key),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$n', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              Text(s.t(label), style: const TextStyle(fontSize: 12)),
            ]),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(s.t(Str.progress), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      const SizedBox(height: 6),
      Row(children: [
        stat('wk-days', wk.daysPlayed, Str.wkDays),
        const SizedBox(width: 6),
        stat('wk-rounds', wk.rounds, Str.wkRounds),
        const SizedBox(width: 6),
        stat('wk-solved', wk.solved, Str.wkSolved),
      ]),
      const SizedBox(height: 10),
      ExcludeSemantics(
        child: SizedBox(
          height: 70,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final d in wk.days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Container(
                    height: 4 + 60 * d.solved / most,
                    decoration: const BoxDecoration(color: kGlow, borderRadius: BorderRadius.vertical(top: Radius.circular(6))),
                  ),
                ),
              ),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      Text(s.t(Str.skills), style: const TextStyle(fontWeight: FontWeight.w800)),
      for (final w in World.values)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(s.t(kSkills[w]!))),
            SizedBox(width: 90, child: LinearProgressIndicator(value: score(w) / (3 * kLevels), minHeight: 8, borderRadius: BorderRadius.circular(4))),
            SizedBox(width: 44, child: Text(' ${score(w)}/${3 * kLevels}', style: const TextStyle(fontSize: 12))),
          ]),
        ),
      if (strong != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('💪 ${s.t(Str.strongest)}: ${s.t(kSkills[strong]!)} · 🌱 ${s.t(Str.practiseNext)}: ${s.t(kSkills[next]!)}', key: const Key('strong-next')),
        ),
    ]);
  }
}

/// The one-time purchase that removes every ad. Only here, behind the parents' gate.
class RemoveAdsCard extends StatelessWidget {
  const RemoveAdsCard({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final f = s.adFree;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(s.t(Str.adsTitle), style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      if (f.owned)
        Text(s.t(Str.adsOff), key: const Key('ads-off'))
      else ...[
        Text(s.t(Str.removeAdsNote)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 6, children: [
          FilledButton(
            key: const Key('remove-ads'),
            onPressed: f.state == StoreState.ready && !f.busy ? f.buy : null,
            child: Text(f.price == null ? s.t(Str.removeAds) : '${s.t(Str.removeAds)} · ${f.price}'),
          ),
          TextButton(key: const Key('restore-ads'), onPressed: f.busy ? null : f.restore, child: Text(s.t(Str.restore))),
        ]),
        if (f.state == StoreState.unavailable) Text(s.t(Str.notOnSale), style: const TextStyle(fontSize: 12)),
      ],
      if (f.note != null) Text(f.note!, key: const Key('ads-note')),
    ]);
  }
}
