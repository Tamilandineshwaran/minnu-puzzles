import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/rewards.dart';
import 'common.dart';
import 'theme.dart';

/// The sticker book: one new sticker for each finished round.
class StickerScreen extends StatelessWidget {
  const StickerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(14), children: [
          const TopBar(title: Str.stickers),
          const SizedBox(height: 8),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${s.stickers.length} / ${kStickers.length}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: .8,
                children: [
                  for (final st in kStickers)
                    Container(
                      key: Key('sticker-${st.id}'),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: s.stickers.contains(st.id) ? kGlow : cs.outlineVariant, width: 3),
                      ),
                      alignment: Alignment.center,
                      child: s.stickers.contains(st.id)
                          ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(st.emoji, style: const TextStyle(fontSize: 34)),
                              Text(s.english ? st.en : st.ta,
                                  textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                            ])
                          : Text('?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cs.onSurface.withValues(alpha: .4))),
                    ),
                ],
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
