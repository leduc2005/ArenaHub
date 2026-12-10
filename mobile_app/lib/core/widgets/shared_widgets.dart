import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';

import '../constants/app_colors.dart';

Color mutedColor(BuildContext context) =>
    Theme.of(context).colorScheme.onSurfaceVariant;

Color cardBgColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkSurface
        : Colors.white;

String gameDisplayName(String? game) => switch (game) {
      'LoL' => 'LMHT',
      'Valorant' => 'VALORANT',
      'AoV' => 'LIÊN QUÂN',
      'Football' => 'BÓNG ĐÁ',
      _ => 'ESPORTS',
    };

class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({super.key, required this.child, this.maxWidth = 720});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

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
            color: AppColors.arenaRed,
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
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? background;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorder = dark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFEAE8EE);
    return Material(
      color: background ?? cardBgColor(context),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: borderColor ?? defaultBorder,
          width: borderColor != null ? 1.2 : 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class CategoryLabel extends StatelessWidget {
  const CategoryLabel(this.category, {super.key, this.game});
  final String? category;
  final String? game;

  @override
  Widget build(BuildContext context) {
    final isEsports = category == 'Esports';
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isEsports
        ? (dark ? AppColors.indigo : AppColors.indigoLight)
        : Theme.of(context).colorScheme.primary;
    final bgColor = isEsports
        ? (dark ? AppColors.esportsTintDark : AppColors.esportsTintLight)
        : (dark ? AppColors.arenaTintDark : AppColors.arenaTint);

    final label = isEsports
        ? (game != null && game!.isNotEmpty && game != 'Football'
            ? gameDisplayName(game)
            : 'ESPORTS')
        : 'BÓNG ĐÁ';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 9),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: .4,
          ),
        ),
      ),
    );
  }
}

class RegionBadge extends StatelessWidget {
  const RegionBadge(this.region, {super.key});
  final String? region;

  @override
  Widget build(BuildContext context) {
    if (region == null || region!.isEmpty) return const SizedBox.shrink();
    final isVn = region == 'VN';
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? AppColors.darkElevated : AppColors.lightElevated,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 7),
        child: Text(
          isVn ? 'VN' : 'QUỐC TẾ',
          style: TextStyle(
            color: mutedColor(context),
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: .3,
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
    this.fallback,
  });

  final String? url;
  final bool esports;
  final bool logo;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final defaultFallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: esports
              ? [const Color(0xFF44337A), AppColors.darkBase]
              : [const Color(0xFF731D32), AppColors.darkBase],
        ),
      ),
      child: Center(
        child: Icon(
          esports ? Icons.sports_esports_outlined : Icons.sports_soccer,
          color: esports ? AppColors.indigo : const Color(0xFFFF9DA8),
          size: logo ? 24 : 32,
        ),
      ),
    );
    final resolvedFallback = fallback ?? defaultFallback;

    final src = url?.trim();
    if (src == null || src.isEmpty) return resolvedFallback;
    if (src.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(
        src,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => resolvedFallback,
        errorBuilder: (_, _, _) => resolvedFallback,
      );
    }
    if (kIsWeb) {
      return Image.network(
        src,
        fit: logo ? BoxFit.contain : BoxFit.cover,
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return resolvedFallback;
        },
        errorBuilder: (_, _, _) => resolvedFallback,
      );
    }
    return CachedNetworkImage(
      imageUrl: src,
      fit: logo ? BoxFit.contain : BoxFit.cover,
      placeholder: (_, _) => resolvedFallback,
      errorWidget: (_, _, _) => resolvedFallback,
    );
  }
}

class HorizontalChipBar extends StatelessWidget {
  const HorizontalChipBar({
    super.key,
    required this.labels,
    required this.value,
    required this.onChanged,
  });

  final List<String> labels;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: [0.0, 0.9, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(right: 28),
          child: Chips(
            labels: labels,
            value: value,
            onChanged: onChanged,
          ),
        ),
      );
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
        ? AppColors.darkElevated
        : AppColors.lightElevated;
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
                backgroundColor:
                    value == label ? colors.primary : idleBackground,
                foregroundColor: value == label
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
                minimumSize: const Size(48, 42),
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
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

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: dark ? AppColors.arenaTintDark : AppColors.arenaTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('Thử lại'),
            ),
        ],
      ),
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
              Icon(icon, color: mutedColor(context), size: 30),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              if (retry != null)
                TextButton(onPressed: retry, child: const Text('Thử lại')),
            ],
          ),
        ),
      );
}

class ShimmerCardList extends StatelessWidget {
  const ShimmerCardList({super.key, this.count = 4, this.height = 104});
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? AppColors.darkSurface : const Color(0xFFECEAEF),
      highlightColor: dark ? AppColors.darkElevated : const Color(0xFFF9F8FA),
      child: Column(
        children: [
          for (var i = 0; i < count; i++)
            Container(
              height: height,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
        ],
      ),
    );
  }
}
