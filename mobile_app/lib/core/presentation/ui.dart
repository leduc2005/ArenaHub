import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const arenaRed = Color(0xffdb2637);
const arenaTint = Color(0xfffff1f3);
const indigo = Color(0xff818cf8);
const slate = Color(0xff0f172a);
const surface = Color(0xff1e293b);

Color muted(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

Color cardColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? surface : Colors.white;

class ArenaMark extends StatelessWidget {
  const ArenaMark({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: arenaRed,
        borderRadius: BorderRadius.circular(size * .24),
      ),
      child: Text(
        'A',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * .65,
          height: 1,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.background,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? background;

  @override
  Widget build(BuildContext context) => Material(
    borderRadius: BorderRadius.circular(16),
    color: background ?? cardColor(context),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class CategoryLabel extends StatelessWidget {
  const CategoryLabel(this.category, {super.key});
  final Object? category;

  @override
  Widget build(BuildContext context) {
    final esport = category == 'Esports';
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = esport
        ? (dark ? indigo : const Color(0xff503baa))
        : Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: esport
            ? (dark ? const Color(0xff28234d) : const Color(0xfff1edff))
            : (dark ? const Color(0xff481e28) : arenaTint),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 9),
        child: Text(
          esport ? 'ESPORTS' : 'BÓNG ĐÁ',
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: .4,
          ),
        ),
      ),
    );
  }
}

class ArenaImage extends StatelessWidget {
  const ArenaImage(
    this.url, {
    super.key,
    this.esports = false,
    this.logo = false,
  });
  final Object? url;
  final bool esports;
  final bool logo;

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: esports
              ? [const Color(0xff44337a), slate]
              : [const Color(0xff731d32), slate],
        ),
      ),
      child: Center(
        child: Icon(
          esports ? Icons.sports_esports_outlined : Icons.sports_soccer,
          color: esports ? indigo : const Color(0xffff9da8),
        ),
      ),
    );
    if (url is! String || (url as String).isEmpty) return fallback;
    final src = url as String;
    if (src.endsWith('.svg')) {
      return SvgPicture.network(
        src,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.network(
      src,
      fit: logo ? BoxFit.contain : BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class Chips extends StatelessWidget {
  const Chips({
    super.key,
    required this.labels,
    required this.value,
    required this.onChanged,
  });
  final List<String> labels;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final idleBackground = theme.brightness == Brightness.dark
        ? const Color(0xff263449)
        : const Color(0xfff5f4f6);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final label in labels)
          Semantics(
            selected: value == label,
            child: TextButton(
              onPressed: () => onChanged(label),
              style: TextButton.styleFrom(
                backgroundColor: value == label
                    ? colors.primary
                    : idleBackground,
                foregroundColor: value == label
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: const StadiumBorder(),
                textStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ),
      ],
    );
  }
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel(
    this.message, {
    super.key,
    this.retry,
    this.icon = Icons.inbox_outlined,
  });
  final String message;
  final VoidCallback? retry;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Panel(
    child: SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Icon(icon, color: muted(context), size: 30),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (retry != null)
            TextButton(onPressed: retry, child: const Text('Thử lại')),
        ],
      ),
    ),
  );
}
