import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/ads.dart';
import '../l10n/strings.dart';
import '../logic/rewards.dart';
import 'common.dart';
import 'sfx.dart';
import 'theme.dart';

/// Stickers: a garden to decorate, and the book of all 24.
class StickerScreen extends StatefulWidget {
  const StickerScreen({super.key, this.startInBook = false});
  final bool startInBook;
  @override
  State<StickerScreen> createState() => _StickerScreenState();
}

class _StickerScreenState extends State<StickerScreen> {
  late bool book = widget.startInBook;
  bool dragging = false; // a sticker is being moved, so the page holds still
  final _rand = Random();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final owned = kStickers.where((st) => s.stickers.contains(st.id)).toList();
    Widget tab(Bi label, bool isBook) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            key: Key(isBook ? 'tab-book' : 'tab-garden'),
            label: Text(s.t(label), style: const TextStyle(fontWeight: FontWeight.w800)),
            selected: book == isBook,
            selectedColor: kGlow,
            onSelected: (_) => setState(() => book = isBook),
          ),
        );
    return Scaffold(
      bottomNavigationBar: s.ads.banner(AdPlace.stickers),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(14), physics: dragging ? const NeverScrollableScrollPhysics() : null, children: [
          const TopBar(title: Str.stickers),
          const SizedBox(height: 8),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                tab(Str.garden, false),
                tab(Str.book, true),
                const Spacer(),
                Text('${s.stickers.length} / ${kStickers.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 10),
              if (book)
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
                )
              else ...[
                _Garden(stickers: owned, onDrag: (d) => setState(() => dragging = d)),
                const SizedBox(height: 8),
                Text(s.t(Str.gardenHelp)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final st in owned)
                    Semantics(
                      button: true,
                      label: s.english ? st.en : st.ta,
                      excludeSemantics: true,
                      child: InkWell(
                        key: Key('tray-${st.id}'),
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Sfx.step(s.sound);
                          if (s.garden.containsKey(st.id)) {
                            s.removeSticker(st.id);
                          } else {
                            s.placeSticker(st.id, .1 + _rand.nextDouble() * .75, .45 + _rand.nextDouble() * .4);
                          }
                        },
                        child: Opacity(
                          opacity: s.garden.containsKey(st.id) ? .45 : 1,
                          child: Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: kGlow, width: 3),
                            ),
                            child: Text(st.emoji, style: const TextStyle(fontSize: 30)),
                          ),
                        ),
                      ),
                    ),
                ]),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Garden extends StatelessWidget {
  const _Garden({required this.stickers, required this.onDrag});
  final List<Sticker> stickers;
  final ValueChanged<bool> onDrag;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final size = (w / 9).clamp(28.0, 48.0);
          return Stack(key: const Key('garden'), children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF8FD3FF), Color(0xFF8FD3FF), Color(0xFF6CC070), Color(0xFF6CC070)],
                    stops: [0, .55, .55, 1],
                  ),
                ),
              ),
            ),
            Positioned(
                right: w * .08,
                top: h * .08,
                child: Container(
                    width: w * .16,
                    height: w * .16,
                    decoration: const BoxDecoration(
                        color: Color(0xFFFFD84D), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0xFFFFD84D), blurRadius: 30)]))),
            Positioned(
                left: -w * .15,
                top: h * .55 - w * .35,
                child: Container(
                    width: w * .7,
                    height: w * .35,
                    decoration: BoxDecoration(color: const Color(0xFF7FCF7A), borderRadius: BorderRadius.vertical(top: Radius.circular(w * .35))))),
            Positioned(
                right: -w * .2,
                top: h * .55 - w * .4,
                child: Container(
                    width: w * .8,
                    height: w * .4,
                    decoration: BoxDecoration(color: const Color(0xFF5FB85F), borderRadius: BorderRadius.vertical(top: Radius.circular(w * .4))))),
            for (final st in stickers)
              if (s.garden[st.id] != null)
                Positioned(
                  left: s.garden[st.id]!.$1 * w - size / 2,
                  top: s.garden[st.id]!.$2 * h - size / 2,
                  // raw pointer events, so the page's scrolling can't steal the drag
                  child: Listener(
                    key: Key('placed-${st.id}'),
                    onPointerDown: (_) => onDrag(true),
                    onPointerUp: (_) => onDrag(false),
                    onPointerCancel: (_) => onDrag(false),
                    onPointerMove: (d) {
                      final p = s.garden[st.id]!;
                      s.placeSticker(st.id, p.$1 + d.delta.dx / w, p.$2 + d.delta.dy / h);
                    },
                    child: Semantics(
                      label: s.english ? st.en : st.ta,
                      child: Text(st.emoji,
                          style: TextStyle(fontSize: size, shadows: const [Shadow(color: Color(0x40000000), offset: Offset(0, 3), blurRadius: 2)])),
                    ),
                  ),
                ),
          ]);
        }),
      ),
    );
  }
}
