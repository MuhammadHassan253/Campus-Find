import 'package:flutter/material.dart';

import '../models/item.dart';
import '../theme/app_theme.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String formatDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

AppBar blueAppBar(String title, {List<Widget>? actions}) {
  return AppBar(title: Text(title), actions: actions);
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 76, height: 76,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
      gradient: const LinearGradient(colors: [AppColors.navy, AppColors.blue]),
      boxShadow: [BoxShadow(color: Colors.black.withAlpha(30), blurRadius: 16, offset: const Offset(0, 6))]),
    child: const Icon(Icons.school_outlined, size: 39, color: Color(0xFFE8C78C)),
  );
}

class ScreenTitle extends StatelessWidget {
  final String text;
  final bool center;
  const ScreenTitle(this.text, {super.key, this.center = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: context.pal.title,
        ),
      ),
    );
  }
}

class SmallText extends StatelessWidget {
  final String text;
  final TextAlign? align;
  const SmallText(this.text, {super.key, this.align});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      style: TextStyle(fontSize: 12, color: context.pal.muted, height: 1.4),
    );
  }
}

class AppField extends StatelessWidget {
  final String? label;
  final String hint;
  final IconData? icon;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool readOnly;
  final bool enabled;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final Widget? suffix;

  const AppField({
    super.key,
    this.label,
    required this.hint,
    this.icon,
    this.controller,
    this.obscure = false,
    this.keyboardType,
    this.maxLines = 1,
    this.readOnly = false,
    this.enabled = true,
    this.onTap,
    this.onChanged,
    this.validator,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: p.label,
            ),
          ),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          maxLines: maxLines,
          readOnly: readOnly,
          enabled: enabled,
          onTap: onTap,
          onChanged: onChanged,
          validator: validator,
          style: TextStyle(fontSize: 13, color: p.body),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon:
                icon == null ? null : Icon(icon, size: 19, color: p.muted),
            suffixIcon: suffix,
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

enum ButtonKind { primary, light, danger }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonKind kind;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = ButtonKind.primary,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    Color bg = p.primary;
    Color fg = Theme.of(context).colorScheme.onPrimary;
    BorderSide side = BorderSide.none;
    if (kind == ButtonKind.light) {
      bg = p.paleBtn;
      fg = p.accent;
      side = BorderSide(color: p.softBorder);
    } else if (kind == ButtonKind.danger) {
      bg = p.dangerBg;
      fg = p.danger;
    }
    final style = ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: bg.withAlpha(120),
      disabledForegroundColor: fg.withAlpha(180),
      elevation: 0,
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: side,
      ),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
    );
    final animatedLabel = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: Text(label, key: ValueKey(label)),
    );
    if (icon == null) {
      return ElevatedButton(onPressed: onPressed, style: style, child: animatedLabel);
    }
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 19),
      label: animatedLabel,
    );
  }
}

class TagChip extends StatelessWidget {
  final String text;
  final bool lost;
  const TagChip(this.text, {super.key, this.lost = false});

  factory TagChip.forType(ItemType t) =>
      TagChip(t == ItemType.lost ? 'LOST' : 'FOUND', lost: t == ItemType.lost);

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: lost ? p.lostBg : p.foundBg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: lost ? p.lost : p.found,
        ),
      ),
    );
  }
}

class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback? onTap;
  const ItemCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: p.border),
            color: p.card,
          ),
          child: Row(
            children: [
              Container(
                width: 94,
                height: 94,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [p.thumbStart, p.thumbEnd],
                  ),
                ),
                child: ItemPhoto(item: item, fit: BoxFit.cover, iconSize: 34),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: p.title,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(spacing: 5, runSpacing: 4, children: [
                      TagChip.forType(item.type),
                      if (item.recovered) const TagChip('RECOVERED'),
                    ]),
                    const SizedBox(height: 4),
                    SmallText('${item.location}\n${item.date}'),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: p.muted, size: 19),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centers page content and limits its width on tablets / wide screens.
class ContentWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ContentWidth({super.key, required this.child, this.maxWidth = 560});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Item cards: 1 column on phones, 2 on tablets, 3 on wide screens.
class ItemGrid extends StatelessWidget {
  final List<Item> items;
  final void Function(Item item) onItemTap;
  const ItemGrid({super.key, required this.items, required this.onItemTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final cols = w >= 1050 ? 3 : (w >= 660 ? 2 : 1);
      const gap = 12.0;
      final cardWidth = (w - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        children: [
          for (final item in items)
            SizedBox(
              width: cardWidth,
              child: ItemCard(item: item, onTap: () => onItemTap(item)),
            ),
        ],
      );
    });
  }
}


/// Shows a small Firestore preview or a legacy report photo.
class ItemPhoto extends StatelessWidget {
  final Item item;
  final BoxFit fit;
  final double iconSize;
  const ItemPhoto({super.key, required this.item, required this.fit, required this.iconSize});

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(item.icon, size: iconSize, color: context.pal.accent);
    final bytes = item.thumbnailBytes ?? item.photoBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return Image.memory(bytes, fit: fit, errorBuilder: (_, _, _) => fallback);
    }
    if (item.photoUrl.isNotEmpty) {
      return Image.network(item.photoUrl, fit: fit, errorBuilder: (_, _, _) => fallback);
    }
    return fallback;
  }
}
