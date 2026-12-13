import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Universal pixel-art sprite renderer for Orna icons.
///
/// Always uses [FilterQuality.none] (nearest-neighbor) so low-res pixel art
/// stays crisp on high-DPI Android, iOS, and Windows screens, and implements
/// the 3-tier fallback cascade:
///   1. Primary local asset (e.g. `assets/materials/foo.png` or `assets/codex/...`)
///   2. Secondary local asset (`assets/codex/materials/foo.png`)
///   3. Remote PlayOrna CDN (`https://playorna.com/static/img/...`) with disk cache
class OrnaSprite extends StatelessWidget {
  const OrnaSprite({
    super.key,
    required this.path,
    this.size = 24,
    this.fallbackIcon = Icons.auto_awesome,
    this.fit = BoxFit.contain,
  });

  final String path;
  final double size;
  final IconData fallbackIcon;
  final BoxFit fit;

  String? _secondaryAssetPath(String primary) {
    if (primary.startsWith('assets/materials/')) {
      final file = primary.substring('assets/materials/'.length);
      return 'assets/codex/materials/$file';
    }
    return null;
  }

  String? _remoteFallbackUrl(String primary) {
    if (primary.startsWith('http://') || primary.startsWith('https://')) {
      return primary;
    }
    if (primary.startsWith('assets/codex/')) {
      final rel = primary.substring('assets/codex/'.length);
      return 'https://playorna.com/static/img/$rel';
    }
    if (primary.startsWith('assets/materials/')) {
      final file = primary.substring('assets/materials/'.length);
      return 'https://playorna.com/static/img/materials/$file';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) {
      return _placeholder(context);
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return _buildNetwork(context, path);
    }

    return Image.asset(
      path,
      width: size,
      height: size,
      fit: fit,
      filterQuality: FilterQuality.none,
      errorBuilder: (context, error, stackTrace) {
        final secondary = _secondaryAssetPath(path);
        if (secondary != null) {
          return Image.asset(
            secondary,
            width: size,
            height: size,
            fit: fit,
            filterQuality: FilterQuality.none,
            errorBuilder: (context, err2, st2) {
              final remote = _remoteFallbackUrl(secondary);
              if (remote != null) return _buildNetwork(context, remote);
              return _placeholder(context);
            },
          );
        }
        final remote = _remoteFallbackUrl(path);
        if (remote != null) {
          return _buildNetwork(context, remote);
        }
        return _placeholder(context);
      },
    );
  }

  Widget _buildNetwork(BuildContext context, String url) {
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: fit,
      filterQuality: FilterQuality.none,
      errorWidget: (context, _, _) => _placeholder(context),
      placeholder: (context, _) => SizedBox(width: size, height: size),
    );
  }

  Widget _placeholder(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Icon(
        fallbackIcon,
        size: size * 0.72,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.45),
      ),
    );
  }
}
