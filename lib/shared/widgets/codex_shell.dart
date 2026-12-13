import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/codex_theme.dart';
import '../../core/timer/timer_provider.dart';

/// Shared background wrapper applying the exact multi-layer radial + linear
/// gradients of `codex-dark`, `light`, `sakura`, or pure `#000000` for `amoled`.
class CodexBackground extends StatelessWidget {
  const CodexBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    if (codex.mode == AppThemeMode.amoled) {
      return ColoredBox(color: Colors.black, child: child);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [codex.background, codex.backgroundBottom],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -1.0),
                    radius: 1.05,
                    colors: [codex.radialGlowColor, Colors.transparent],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Unified header shown on Home (and reusable on primary screens) with brand,
/// Events & Calculator buttons, and live 05:00 UTC shop reset countdown.
class CodexTopHeader extends ConsumerWidget {
  const CodexTopHeader({
    super.key,
    this.onRefresh,
    this.showQuickActions = true,
  });

  final VoidCallback? onRefresh;
  final bool showQuickActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider.select((s) => s.isEs));
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 680;

    return Container(
      decoration: BoxDecoration(
        color: codex.toolbarBg,
        border: Border(bottom: BorderSide(color: codex.lineColor)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 20,
        vertical: 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              // Brand left
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => context.go('/home'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/icon/last_codex.png',
                      width: 38,
                      height: 38,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.shield,
                        color: codex.gold,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'LASTRESOURCES',
                          style: TextStyle(
                            fontFamily: 'Cinzel',
                            fontSize: isCompact ? 15 : 18,
                            fontWeight: FontWeight.w700,
                            color: codex.gold,
                            letterSpacing: 1.1,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          isEs ? 'Pronóstico de Gremios' : 'Guild Forecast',
                          style: TextStyle(
                            fontSize: 11,
                            color: codex.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Right group: Events + Calculator + Isolated Countdown
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (showQuickActions) ...[
                    _HeaderGoldButton(
                      icon: Icons.auto_awesome,
                      label: isEs ? 'EVENTOS' : 'EVENTS',
                      onTap: () => context.push('/events'),
                    ),
                    _HeaderGoldButton(
                      icon: Icons.calculate_outlined,
                      label: isEs ? 'CALCULADORA' : 'CALCULATOR',
                      accentColor: const Color(0xFFE5A93C),
                      onTap: () => context.push('/proofs'),
                    ),
                  ],
                  _HeaderCountdownBlock(isEs: isEs, onRefresh: onRefresh),
                ],
              ),
            ],
          ),
          _HeaderStaleWarning(isEs: isEs),
        ],
      ),
    );
  }
}

class _HeaderCountdownBlock extends ConsumerWidget {
  const _HeaderCountdownBlock({required this.isEs, this.onRefresh});

  final bool isEs;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codex = context.codex;
    final timer = ref.watch(timerProvider);

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: codex.countdownBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: codex.lineColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isEs ? 'REINICIO DE TIENDAS' : 'GUILD RESET',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.7,
                    color: codex.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: codex.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: codex.gold.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    timer.localResetTime,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: codex.goldBright,
                    ),
                  ),
                ),
                if (onRefresh != null) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: onRefresh,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(Icons.refresh, size: 15, color: codex.gold),
                    ),
                  ),
                ],
              ],
            ),
            Text(
              timer.countdownStr,
              style: TextStyle(
                fontFamily: 'Cinzel',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: codex.goldBright,
                letterSpacing: 1.2,
                shadows: codex.isDark
                    ? [
                        Shadow(
                          color: codex.gold.withValues(alpha: 0.45),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStaleWarning extends ConsumerWidget {
  const _HeaderStaleWarning({required this.isEs});

  final bool isEs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isStale = ref.watch(timerProvider.select((t) => t.isStale));
    if (!isStale) return const SizedBox.shrink();
    final codex = context.codex;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: codex.gold.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: codex.gold.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 15, color: codex.goldBright),
            const SizedBox(width: 6),
            Text(
              isEs
                  ? 'Sincronizando con el Excel (~10 min)...'
                  : 'Syncing with live Sheet (~10 min)...',
              style: TextStyle(fontSize: 12, color: codex.textLight),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderGoldButton extends StatelessWidget {
  const _HeaderGoldButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accentColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final borderCol = accentColor ?? codex.gold;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderCol),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                borderCol.withValues(alpha: 0.22),
                borderCol.withValues(alpha: 0.08),
              ],
            ),
            boxShadow: codex.isDark
                ? [
                    BoxShadow(
                      color: borderCol.withValues(alpha: 0.2),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: borderCol),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Cinzel',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: codex.isDark ? codex.goldBright : codex.gold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Main 5-tab Shell with the exact floating semicircular bottom navigation bar
/// from `tabs.page.scss` (`codex-semicircular-bar`).
class CodexMainShell extends ConsumerWidget {
  const CodexMainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;
    final currentIndex = navigationShell.currentIndex;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: CodexBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Positioned.fill(
                  child: navigationShell,
                ),
                // Floating semicircular bottom navigation bar (RepaintBoundary, no heavy live blur on scroll)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 500),
                        child: RepaintBoundary(
                          child: Container(
                            height: 64,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: codex.navBarBg,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(26),
                                topRight: Radius.circular(26),
                              ),
                              border: Border.all(color: codex.navBarBorder, width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: codex.cardShadow,
                                  blurRadius: 20,
                                  offset: const Offset(0, -4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _NavTabItem(
                                  icon: Icons.home_rounded,
                                  label: isEs ? 'Inicio' : 'Home',
                                  selected: currentIndex == 0,
                                  onTap: () => navigationShell.goBranch(0, initialLocation: currentIndex == 0),
                                ),
                                _NavTabItem(
                                  icon: Icons.calendar_month_rounded,
                                  label: isEs ? 'Calendario' : 'Calendar',
                                  selected: currentIndex == 1,
                                  onTap: () => navigationShell.goBranch(1, initialLocation: currentIndex == 1),
                                ),
                                _NavTabItem(
                                  svgAsset: 'assets/icon/tower.svg',
                                  label: 'Towers',
                                  selected: currentIndex == 2,
                                  onTap: () => navigationShell.goBranch(2, initialLocation: currentIndex == 2),
                                ),
                                _NavTabItem(
                                  icon: Icons.menu_book_rounded,
                                  label: 'Codex',
                                  selected: currentIndex == 3,
                                  onTap: () => navigationShell.goBranch(3, initialLocation: currentIndex == 3),
                                ),
                                _NavTabItem(
                                  icon: Icons.settings_rounded,
                                  label: isEs ? 'Ajustes' : 'Settings',
                                  selected: currentIndex == 4,
                                  onTap: () => navigationShell.goBranch(4, initialLocation: currentIndex == 4),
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
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    this.icon,
    this.svgAsset,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData? icon;
  final String? svgAsset;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final color = selected ? codex.navIconActive : codex.navIconInactive;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: codex.gold.withValues(alpha: 0.18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: selected ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: svgAsset != null
                    ? SvgPicture.asset(
                        svgAsset!,
                        width: 22,
                        height: 22,
                        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                      )
                    : Icon(icon, size: 22, color: color),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact Fan Disclaimer Footer matching `.codex-footer` in `global.scss`.
class CodexFooter extends ConsumerWidget {
  const CodexFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;

    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 88),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: codex.lineColor)),
      ),
      child: Column(
        children: [
          Text(
            'LASTRESOURCES',
            style: TextStyle(
              fontFamily: 'Cinzel',
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: codex.gold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            isEs
                ? 'Aplicación comunitaria creada por fans para Orna / Hero of Aethric. No afiliada a Northern Forge Studios.'
                : 'Community fan-made companion app for Orna / Hero of Aethric. Not affiliated with Northern Forge Studios.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              color: codex.textMuted.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
