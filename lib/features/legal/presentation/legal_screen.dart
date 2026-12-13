import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';

class LegalScreen extends ConsumerWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;

    return CodexBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: codex.toolbarBg,
          foregroundColor: codex.gold,
          title: Text(
            isEs ? 'AVISO LEGAL Y CRÉDITOS' : 'LEGAL & CREDITS',
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: codex.boxBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: codex.lineColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LastResources Native',
                        style: TextStyle(
                          fontFamily: 'Cinzel',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: codex.goldBright,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isEs
                            ? 'LastResources es una herramienta comunitaria sin fines de lucro creada por fans para Orna: The GPS RPG y Hero of Aethric. Todos los nombres, sprites y marcas pertenecen a Northern Forge Studios.'
                            : 'LastResources is a non-profit fan-made companion app for Orna: The GPS RPG and Hero of Aethric. All game names, sprites, and trademarks belong to Northern Forge Studios.',
                        style: TextStyle(color: codex.textLight, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
