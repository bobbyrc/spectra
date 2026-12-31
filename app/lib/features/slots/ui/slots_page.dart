import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:chameleon/chameleon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide ConnectionState;
import 'package:spectra_ui/spectra_ui.dart';

import '../../../core/errors/problem_view.dart';
import '../../../core/format/tag_labels.dart';
import '../../../core/routing/routes.dart';
import '../../../core/session/active_device.dart';
import '../../../core/session/device_status.dart';
import '../../../core/session/session_streams.dart';
import '../../../l10n/app_localizations.dart';
import '../state/live_slot_ids_provider.dart';
import '../state/slot_editor_controller.dart';
import '../state/slot_view.dart';
import '../state/slot_views_provider.dart';
import 'device_slot_lights.dart';
import 'slot_card.dart';

/// Spec 7.7 step 2: the home screen. Wide (pane 620 or more) shows a hero
/// with the live slot and a four-column grid; narrower shows the phone
/// layout with a stack of the other filled slots. State is
/// `slotViewsProvider`; a tap that makes a slot live goes through
/// `slotEditorProvider`.
class SlotsPage extends ConsumerStatefulWidget {
  const SlotsPage({this.onChangeCard, super.key});

  /// Null hides "Change card". The router wires it; this screen never imports
  /// the cards feature.
  final ChangeCard? onChangeCard;

  @override
  ConsumerState<SlotsPage> createState() => _SlotsPageState();
}

class _SlotsPageState extends ConsumerState<SlotsPage> {
  /// The slot the last make-live was started from. Held here because the
  /// editor provider is autoDispose: watching it is what keeps its failure on
  /// screen, and what tells us a make-live is still in flight.
  int? _tapped;
  // Keeps the editor alive until its result is read: a refused write can
  // finish before the next frame, and nothing would be watching it then.
  ProviderSubscription<AsyncValue<void>>? _editing;

  static const double _wideBreakpoint = 620;
  static const double _heroNarrowBreakpoint = 700;
  static const double _wideHeroWidth = 304;
  static const double _narrowHeroWidth = 240;
  static const double _gridGap = 16;
  static const double _stripStep = 60;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SlotView> views = ref.watch(slotViewsProvider);

    if (views.isEmpty) {
      return SpectraPage(
        title: l10n.slotsTitle,
        children: <Widget>[
          SpectraGroup(
            children: <Widget>[SpectraListTile(title: l10n.slotsEmpty)],
          ),
        ],
      );
    }

    final AsyncValue<void>? tapped = _tapped == null
        ? null
        : ref.watch(slotEditorProvider(_tapped!));
    final bool busy = tapped?.isLoading ?? false;
    final Object? problem = tapped?.error;
    final Widget? problemView = problem == null
        ? null
        : ProblemView(
            error: problem,
            variant: SpectraButtonVariant.secondary,
            onAction: () =>
                ref.read(slotEditorProvider(_tapped!).notifier).reset(),
          );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return constraints.maxWidth >= _wideBreakpoint
            ? _wide(context, views, constraints, busy, problemView)
            : _narrow(context, views, busy, problemView);
      },
    );
  }

  // ----- wide ---------------------------------------------------------------

  Widget _wide(
    BuildContext context,
    List<SlotView> views,
    BoxConstraints constraints,
    bool busy,
    Widget? problemView,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SlotView? live = views.where((SlotView v) => v.isActive).firstOrNull;
    final ({String? hf, String? lf})? ids = live == null
        ? null
        : liveSlotIdsFor(ref.watch(liveSlotIdsProvider));
    final double heroWidth = constraints.maxWidth < _heroNarrowBreakpoint
        ? _narrowHeroWidth
        : _wideHeroWidth;

    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < views.length; i += 4) {
      final List<SlotView> chunk = views.sublist(
        i,
        math.min(i + 4, views.length),
      );
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (int j = 0; j < 4; j++) ...<Widget>[
              if (j > 0) const SizedBox(width: _gridGap),
              Expanded(
                child: j < chunk.length
                    ? _gridCell(context, l10n, chunk[j], busy)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }

    return SpectraPage(
      title: l10n.slotsTitle,
      maxContentWidth: double.infinity,
      children: <Widget>[
        if (problemView != null) ...<Widget>[
          problemView,
          const SizedBox(height: SpectraSpacing.lg),
        ],
        if (live == null)
          Text(
            l10n.slotsNoneLive,
            style: SpectraTypography.body.copyWith(
              color: SpectraTheme.of(context).colors.textSecondary,
            ),
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: heroWidth,
                // Cross-fades when the live slot changes. The card on its way
                // out is neither tappable nor read out a second time.
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : SpectraMotion.medium,
                  layoutBuilder: (Widget? current, List<Widget> previous) =>
                      Stack(
                        alignment: Alignment.topLeft,
                        children: <Widget>[
                          for (final Widget w in previous)
                            IgnorePointer(child: ExcludeSemantics(child: w)),
                          ?current,
                        ],
                      ),
                  child: SlotCardFace(
                    key: ValueKey<int>(live.index),
                    view: live,
                    size: SpectraCardSize.large,
                    id: ids?.hf ?? ids?.lf,
                  ),
                ),
              ),
              const SizedBox(width: 28),
              Expanded(child: _heroText(context, l10n, live, ids, busy)),
            ],
          ),
        const SizedBox(height: 28),
        ...rows,
      ],
    );
  }

  Widget _heroText(
    BuildContext context,
    AppLocalizations l10n,
    SlotView live,
    ({String? hf, String? lf})? ids,
    bool busy,
  ) {
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    final String name = slotName(live, l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            _Dot(color: colors.connected),
            const SizedBox(width: SpectraSpacing.sm),
            Flexible(
              child: Text(
                l10n.slotsLiveIn(live.number),
                overflow: TextOverflow.ellipsis,
                style: SpectraTypography.label.copyWith(
                  color: colors.connected,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          name,
          overflow: TextOverflow.ellipsis,
          style: SpectraTypography.headline.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 14),
        SpectraFieldList(
          fields: <SpectraField>[
            SpectraField(
              l10n.slotSenseHf,
              live.hasHf ? tagTypeLabel(live.slot.hfType, l10n) : null,
              mono: ids?.hf,
            ),
            SpectraField(
              l10n.slotSenseLf,
              live.hasLf ? tagTypeLabel(live.slot.lfType, l10n) : null,
              mono: ids?.lf,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            if (widget.onChangeCard != null) ...<Widget>[
              SpectraButton(
                label: l10n.slotChangeCard,
                onPressed: busy
                    ? null
                    : () =>
                          unawaited(widget.onChangeCard!(context, live.index)),
              ),
              const SizedBox(width: SpectraSpacing.sm),
            ],
            SpectraButton(
              label: l10n.slotEdit,
              variant: SpectraButtonVariant.secondary,
              onPressed: () => _open(context, live.index),
            ),
          ],
        ),
      ],
    );
  }

  Widget _gridCell(
    BuildContext context,
    AppLocalizations l10n,
    SlotView view,
    bool busy,
  ) {
    final bool filled = !view.isEmpty;
    final Widget card = SlotCardFace(
      key: Key('slotCard-${view.number}'),
      view: view,
      selected: view.isActive,
      onTap: () => _tap(context, view, busy),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // An empty tile is opened through its key here; a filled one through
        // its pencil, below.
        if (filled)
          card
        else
          KeyedSubtree(key: Key('editSlot-${view.number}'), child: card),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
          child: SlotCaption(
            view: view,
            trailing: filled
                ? SpectraIconButton(
                    key: Key('editSlot-${view.number}'),
                    glyph: SpectraGlyph.edit,
                    label: l10n.slotEditNumber(view.number),
                    onPressed: () => _open(context, view.index),
                    size: 28,
                    iconSize: 14,
                    color: SpectraTheme.of(context).colors.textMuted,
                  )
                : null,
          ),
        ),
      ],
    );
  }

  // ----- narrow -------------------------------------------------------------

  Widget _narrow(
    BuildContext context,
    List<SlotView> views,
    bool busy,
    Widget? problemView,
  ) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    final SlotView? live = views.where((SlotView v) => v.isActive).firstOrNull;
    final ({String? hf, String? lf})? ids = live == null
        ? null
        : liveSlotIdsFor(ref.watch(liveSlotIdsProvider));
    final List<SlotView> others = <SlotView>[
      for (final SlotView v in views)
        if (!v.isActive && !v.isEmpty) v,
    ];
    final List<SlotView> empties = <SlotView>[
      for (final SlotView v in views)
        if (v.isEmpty) v,
    ];
    final TransportKind? kind = ref.watch(activeSessionProvider)?.device.kind;
    final DeviceInfo? info = ref.watch(deviceInfoProvider).value;
    final BatteryInfo? battery = ref.watch(batteryProvider).value;

    return SpectraPage(
      title: deviceModelName(l10n, info, fallback: l10n.navSlots),
      subtitle: deviceStatusLine(l10n, kind: kind, battery: battery),
      maxContentWidth: 420,
      children: <Widget>[
        if (problemView != null) ...<Widget>[
          problemView,
          const SizedBox(height: SpectraSpacing.lg),
        ],
        if (live != null)
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) => SizedBox(
              width: double.infinity,
              child: SlotCardFace(
                key: Key('editSlot-${live.number}'),
                view: live,
                size: c.maxWidth >= 340
                    ? SpectraCardSize.large
                    : SpectraCardSize.medium,
                id: ids?.hf ?? ids?.lf,
                onTap: () => _open(context, live.index),
              ),
            ),
          ),
        const SizedBox(height: SpectraSpacing.md),
        Row(
          children: <Widget>[
            if (live == null)
              Expanded(
                child: Text(
                  l10n.slotsNoneLive,
                  style: SpectraTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              )
            else ...<Widget>[
              _Dot(color: colors.connected),
              const SizedBox(width: SpectraSpacing.sm),
              Expanded(
                child: Text(
                  l10n.slotsLiveIn(live.number),
                  overflow: TextOverflow.ellipsis,
                  style: SpectraTypography.label.copyWith(
                    color: colors.connected,
                  ),
                ),
              ),
            ],
            const DeviceSlotLights(),
          ],
        ),
        const SizedBox(height: 24),
        if (others.isNotEmpty) ...<Widget>[
          Text(
            l10n.slotsOther,
            style: SpectraTypography.label.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: 10),
          _stack(context, l10n, others, busy),
          const SizedBox(height: 24),
        ],
        if (empties.isNotEmpty) ...<Widget>[
          Text(
            l10n.slotsEmptyOnes,
            style: SpectraTypography.label.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double w = (c.maxWidth - 3 * SpectraSpacing.sm) / 4;
              return Wrap(
                spacing: SpectraSpacing.sm,
                runSpacing: SpectraSpacing.sm,
                children: <Widget>[
                  for (final SlotView v in empties)
                    SizedBox(
                      width: w,
                      child: _EmptyTile(
                        key: Key('editSlot-${v.number}'),
                        number: v.number,
                        label: l10n.slotEditNumber(v.number),
                        onTap: () => _open(context, v.index),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  /// The other filled slots as overlapping strips: each shows its top
  /// [_stripStep] pixels, and the last one is whole.
  Widget _stack(
    BuildContext context,
    AppLocalizations l10n,
    List<SlotView> others,
    bool busy,
  ) {
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double cardHeight = c.maxWidth / SpectraCardFace.aspectRatio;
        final double total = _stripStep * (others.length - 1) + cardHeight;
        return SizedBox(
          height: total,
          child: Stack(
            children: <Widget>[
              for (int i = 0; i < others.length; i++) ...<Widget>[
                Positioned(
                  top: _stripStep * i,
                  left: 0,
                  right: 0,
                  height: cardHeight,
                  child: SlotCardFace(
                    view: others[i],
                    size: SpectraCardSize.stack,
                    namePrefix: '${others[i].number}  ',
                    onTap: () => _tap(context, others[i], busy),
                  ),
                ),
                Positioned(
                  top: _stripStep * i + 2,
                  right: 4,
                  child: SpectraIconButton(
                    key: Key('editSlot-${others[i].number}'),
                    glyph: SpectraGlyph.edit,
                    label: l10n.slotEditNumber(others[i].number),
                    onPressed: () => _open(context, others[i].index),
                    iconSize: 14,
                    // The card's own ink, so the pencil reads on the strip.
                    color: others[i].isEnabled
                        ? SpectraCardFace.inkOn(
                            others[i].color == null
                                ? SpectraCardFace.unknownColor
                                : Color(others[i].color!),
                          )
                        : colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // ----- actions ------------------------------------------------------------

  /// A filled, enabled, not-live slot is made live; anything else opens its
  /// editor. Ignored while a make-live is still in flight.
  void _tap(BuildContext context, SlotView view, bool busy) {
    if (busy) return;
    if (view.isEmpty || !view.isEnabled || view.isActive) {
      _open(context, view.index);
      return;
    }
    setState(() => _tapped = view.index);
    _editing?.close();
    _editing = ref.listenManual(slotEditorProvider(view.index), (_, _) {});
    unawaited(ref.read(slotEditorProvider(view.index).notifier).makeActive());
  }

  void _open(BuildContext context, int index) =>
      GoRouter.of(context).go(AppRoutes.slot(index));
}

/// The 8 px status dot beside a live line.
class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: const SizedBox(width: 8, height: 8),
  );
}

/// An empty slot on the phone: a dashed, numbered tile. Opens the editor.
class _EmptyTile extends StatelessWidget {
  const _EmptyTile({
    required this.number,
    required this.label,
    required this.onTap,
    super.key,
  });

  final int number;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SpectraColorScheme colors = SpectraTheme.of(context).colors;
    return SpectraTappable(
      onTap: onTap,
      semanticsLabel: label,
      borderRadius: BorderRadius.circular(9),
      child: SizedBox(
        height: 44,
        child: CustomPaint(
          painter: _DashedOutlinePainter(colors.borderStrong),
          child: Center(
            child: Text(
              // l10n-exempt: a slot number, not language
              '$number',
              style: SpectraTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A dashed rounded outline, 4 on and 3 off, as the card face draws its
/// empty outline.
class _DashedOutlinePainter extends CustomPainter {
  const _DashedOutlinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0.75, 0.75, size.width - 1.5, size.height - 1.5),
          const Radius.circular(9),
        ),
      );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final PathMetric metric in path.computeMetrics()) {
      double at = 0;
      while (at < metric.length) {
        canvas.drawPath(
          metric.extractPath(at, math.min(at + 4, metric.length)),
          paint,
        );
        at += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedOutlinePainter old) => old.color != color;
}
