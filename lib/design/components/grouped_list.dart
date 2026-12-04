import 'package:cupertino_ui/cupertino_ui.dart';

import '../theme/app_theme.dart';
import '../tokens/app_metrics.dart';
import 'pressable.dart';

/// Inset grouped section (Settings-style): optional header and footer, a
/// rounded surface, and inset hairline separators between rows.
class InsetSection extends StatelessWidget {
  const InsetSection({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.separatorInset = 16,
  });

  final List<Widget> children;
  final String? header;
  final String? footer;
  final double separatorInset;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hairline = 1 / MediaQuery.devicePixelRatioOf(context);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(
          Padding(
            padding: EdgeInsetsDirectional.only(start: separatorInset),
            child: SizedBox(
              height: hairline,
              child: ColoredBox(color: c.separator),
            ),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.md,
              AppSpace.xl,
              AppSpace.md,
              AppSpace.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                header!.toUpperCase(),
                style: context.text.footnote.copyWith(
                  color: c.secondaryLabel,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          )
        else
          const SizedBox(height: AppSpace.lg),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.surface,
            shape: AppRadii.shape(AppRadii.cell),
          ),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(AppRadii.cell),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.md,
              AppSpace.xs,
              AppSpace.md,
              0,
            ),
            child: Text(
              footer!,
              style: context.text.footnote.copyWith(color: c.secondaryLabel),
            ),
          ),
      ],
    );
  }
}

/// A row in an [InsetSection]. Reflows for large text: when the text
/// scale is big, the trailing accessory moves under the title.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.chevron,
    this.semanticLabel,
    this.selected = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool? chevron;
  final String? semanticLabel;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final large = MediaQuery.textScalerOf(context).scale(16) > 24;
    final showChevron = chevron ?? onTap != null;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: context.text.body.copyWith(color: selected ? c.tint : c.label),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle!,
              style: context.text.subheadline.copyWith(color: c.secondaryLabel),
            ),
          ),
        if (large && trailing != null)
          Padding(padding: const EdgeInsets.only(top: 6), child: trailing!),
      ],
    );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpace.hit + 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: 10,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpace.sm),
            ],
            Expanded(child: texts),
            if (!large && trailing != null) ...[
              const SizedBox(width: AppSpace.xs),
              trailing!,
            ],
            if (showChevron) ...[
              const SizedBox(width: AppSpace.xs),
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: c.tertiaryLabel,
              ),
            ],
          ],
        ),
      ),
    );
    final bg = selected
        ? c.tint.withValues(alpha: c.isDark ? 0.22 : 0.12)
        : null;
    final content = bg == null ? row : ColoredBox(color: bg, child: row);
    if (onTap == null) return Semantics(label: semanticLabel, child: content);
    // Always give the button its own label: when the row is partly scrolled
    // out of view its child texts are clipped from the semantics tree.
    return Pressable(
      onPressed: onTap,
      semanticLabel: semanticLabel ?? [title, ?subtitle].join(', '),
      excludeSemantics: true,
      selected: selected,
      pressedScale: 1,
      borderRadius: 0,
      child: content,
    );
  }
}

/// A row with a switch.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ListRow(
        title: title,
        subtitle: subtitle,
        chevron: false,
        trailing: CupertinoSwitch(
          value: value,
          activeTrackColor: context.colors.success,
          onChanged: onChanged,
        ),
        onTap: () => onChanged(!value),
      ),
    );
  }
}
