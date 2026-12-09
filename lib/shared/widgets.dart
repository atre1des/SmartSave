import 'package:flutter/material.dart';

import '../l10n/app_locale.dart';
import 'theme.dart';
import 'glass.dart';

String formatTenge(int amount) {
  final digits = amount.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ' ',
  );
  return '${amount < 0 ? '−' : ''}$grouped ₸';
}

String formatSignedTenge(int amount, {required bool income}) =>
    '${income ? '+' : '−'}${formatTenge(amount).replaceAll('−', '')}';

String formatShortDate(DateTime date) =>
    '${date.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][date.month - 1]} ${date.year}';

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.trailing, this.onTrailing});
  final String title;
  final String? trailing;
  final VoidCallback? onTrailing;

  @override
  Widget build(BuildContext context) {
    final heading = Text(title, style: Theme.of(context).textTheme.titleMedium);
    final action = trailing;
    if (action == null) return heading;

    return Row(
      children: [
        Expanded(child: heading),
        const SizedBox(width: 8),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            heightFactor: 1,
            child: CompactAction(label: action, onPressed: onTrailing),
          ),
        ),
      ],
    );
  }
}

class CompactAction extends StatelessWidget {
  const CompactAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = FilledButton.styleFrom(
      backgroundColor: colors.accentSurface(colors.highlight),
      foregroundColor: colors.text,
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      textStyle: Theme.of(context).textTheme.labelMedium,
    );
    final text = Text(label, textAlign: TextAlign.center);
    final glyph = icon;
    return glyph == null
        ? FilledButton.tonal(onPressed: onPressed, style: style, child: text)
        : FilledButton.tonalIcon(
            onPressed: onPressed,
            style: style,
            icon: Icon(glyph, size: 17),
            label: text,
          );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = color ?? colors.surface;
    final radius = BorderRadius.circular(16);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: fill == colors.surface
          ? BorderSide(color: colors.outline)
          : BorderSide.none,
    );
    final content = SizedBox(
      width: double.infinity,
      child: Padding(padding: padding, child: child),
    );
    return Material(
      color: fill,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 52,
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
      label: Text(label),
    ),
  );
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    showCheckmark: false,
    labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: selected ? context.colors.onSelection : context.colors.text,
    ),
    backgroundColor: context.colors.surface,
    selectedColor: context.colors.selection,
    side: BorderSide(
      color: selected ? context.colors.selection : context.colors.fieldOutline,
    ),
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
  );
}

class ProgressTrack extends StatelessWidget {
  const ProgressTrack({
    super.key,
    required this.value,
    this.height = 10,
    this.color,
  });
  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: target, end: target),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      builder: (context, progress, _) => ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(
          value: progress,
          minHeight: height,
          backgroundColor: context.colors.accentSurface(context.colors.outline),
          color: color ?? context.colors.progress,
        ),
      ),
    );
  }
}

class LabeledValue extends StatelessWidget {
  const LabeledValue({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
  });
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: FilledButton(
      onPressed: busy ? null : onPressed,

      child: busy
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    ),
  );
}

class SecondaryAction extends StatelessWidget {
  const SecondaryAction({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: OutlinedButton(
      onPressed: onPressed,

      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    ),
  );
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<({String label, Widget icon})> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(18, 5, 18, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: GlassSurface(
            radius: 36,
            padding: const EdgeInsets.all(5),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedPositionedDirectional(
                    duration: duration,
                    curve: Curves.easeOutBack,
                    start:
                        constraints.maxWidth *
                        selectedIndex /
                        destinations.length,
                    width: constraints.maxWidth / destinations.length,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.action.withValues(
                            alpha: colors.isDark ? .16 : .08,
                          ),
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < destinations.length; i++)
                        Expanded(
                          child: Semantics(
                            selected: i == selectedIndex,
                            button: true,
                            label: destinations[i].label,
                            child: Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(28),
                                onTap: () => onSelected(i),
                                child: ExcludeSemantics(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                      horizontal: 3,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        destinations[i].icon,
                                        const SizedBox(height: 3),
                                        Text(
                                          destinations[i].label,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: i == selectedIndex
                                                ? colors.action
                                                : colors.muted,
                                            fontWeight: i == selectedIndex
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The title occupies its own row so toolbar actions never squeeze the heading.
class EditorialHeader extends StatelessWidget implements PreferredSizeWidget {
  const EditorialHeader({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.bottom,
  });

  final Widget title;
  final Widget? leading;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(108 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final back =
        leading ??
        (ModalRoute.of(context)?.impliesAppBarDismissal == true
            ? const BackButton()
            : null);
    return Material(
      color: context.colors.canvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 20, end: 16),
                child: Row(
                  children: [
                    if (back != null) GlassSurface(radius: 24, child: back),
                    const Spacer(),
                    for (final action in actions)
                      GlassSurface(radius: 24, child: action),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 10),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    header: true,
                    child: DefaultTextStyle(
                      style: glassTitle(
                        context,
                      ).copyWith(fontSize: 34, letterSpacing: -1.25),
                      child: LayoutBuilder(
                        builder: (context, constraints) => FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth,
                            ),
                            child: title,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

/// A quiet, borderless surface for related financial records and controls.
class RecordGroup extends StatelessWidget {
  const RecordGroup({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final content = Padding(
      padding: padding,
      child: SizedBox(width: double.infinity, child: child),
    );
    return Material(
      color:
          color == null ||
              color == colors.surface ||
              color == colors.subtleSurface
          ? colors.groupedSurface
          : color,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}

/// A complete navigation target that wraps its content at large text sizes.
class NavigationCell extends StatelessWidget {
  const NavigationCell({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.detail,
    this.value,
    this.accent,
    this.warm = false,
    this.warmIcon = false,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final String? detail;
  final String? value;
  final Color? accent;
  final bool warm;
  final bool warmIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = Theme.of(context).textTheme;
    final foreground = warm ? colors.onWarmSurface : colors.text;
    final secondary = warm ? colors.onWarmSurface : colors.muted;
    final highlightedIcon = warm || warmIcon;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return (warm ? foreground : colors.action).withValues(alpha: .16);
          }
          if (states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered)) {
            return (warm ? foreground : colors.action).withValues(alpha: .10);
          }
          return null;
        }),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: warm
                        ? colors.warmAccent
                        : warmIcon
                        ? colors.warmSurface
                        : colors.accentSurface(accent ?? colors.highlight),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Icon(
                      icon,
                      size: 20,
                      color: highlightedIcon
                          ? colors.onWarmSurface
                          : colors.action,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: type.titleMedium?.copyWith(color: foreground),
                      ),
                      if (value case final amount?)
                        Text(
                          amount,
                          style: type.titleLarge?.copyWith(color: foreground),
                        ),
                      if (detail case final subtitle?) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: type.bodySmall?.copyWith(color: secondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, size: 19, color: secondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FinancialFigure extends StatelessWidget {
  const FinancialFigure(this.value, {super.key, this.label});

  final String value;
  final String? label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null)
        Text(label!, style: Theme.of(context).textTheme.bodyMedium),
      FittedBox(
        alignment: AlignmentDirectional.centerStart,
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: glassTitle(context).copyWith(
            fontSize: 42,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    ],
  );
}

Future<T?> showEditorSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(child: builder(context)),
    ),
  ),
);

class EditorSheet extends StatelessWidget {
  const EditorSheet({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DefaultTextStyle(
          style: glassTitle(context).copyWith(fontSize: 26),
          child: title,
        ),
        const SizedBox(height: 16),
        content,
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: actions,
        ),
      ],
    ),
  );
}

/// Reusable educational disclaimer banner shown on all investment and deposit screens.
class EducationalDisclaimerBanner extends StatelessWidget {
  const EducationalDisclaimerBanner({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final resolvedText = text ?? context.l10n.investEducationalDisclaimer;
    return RecordGroup(
      color: context.colors.noticeSurface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 18,
            color: context.colors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              resolvedText,
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                color: context.colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
