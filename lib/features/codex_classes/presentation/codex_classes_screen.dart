import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/settings/settings_provider.dart';
import '../../../core/theme/codex_theme.dart';
import '../../../shared/widgets/codex_shell.dart';
import '../../../shared/widgets/orna_sprite.dart';

class _ClassNode {
  const _ClassNode(this.name, this.sprite, {this.subclass, this.isHybrid = false});
  final String name;
  final String sprite;
  final String? subclass;
  final bool isHybrid;
}

class _TierRow {
  const _TierRow(this.tier, this.level, this.classes);
  final int tier;
  final int level;
  final List<_ClassNode> classes;
}

class _ClassFamily {
  const _ClassFamily({
    required this.name,
    required this.pathEs,
    required this.pathEn,
    required this.color,
    required this.tiers,
  });
  final String name;
  final String pathEs;
  final String pathEn;
  final Color color;
  final List<_TierRow> tiers;
}

const List<_ClassFamily> _classFamilies = [
  _ClassFamily(
    name: 'Valor',
    pathEs: 'Senda del Guerrero',
    pathEn: 'Path of the Warrior',
    color: Color(0xFF2563EB),
    tiers: [
      _TierRow(1, 1, [_ClassNode('Warrior', 'assets/codex/classes2/warrior/warrior.png', subclass: 'Cataphract')]),
      _TierRow(2, 25, [_ClassNode('Footsoldier', 'assets/codex/classes2/footsoldier/footsoldier.png')]),
      _TierRow(3, 50, [_ClassNode('Squire', 'assets/codex/classes2/squire/squire.png', subclass: 'Cataphract')]),
      _TierRow(4, 75, [
        _ClassNode('Lancer', 'assets/codex/classes2/lancer/lancer.png'),
        _ClassNode('Spellsword', 'assets/codex/classes2/spellsword/spellsword.png', isHybrid: true),
      ]),
      _TierRow(5, 100, [_ClassNode('Cavalry', 'assets/codex/classes2/cavalry/cavalry.png')]),
      _TierRow(6, 125, [_ClassNode('Templar', 'assets/codex/classes2/templar/templar.png', subclass: 'Tamer')]),
      _TierRow(7, 150, [
        _ClassNode('Majistrate', 'assets/codex/classes2/majistrate/majistrate.png'),
        _ClassNode('Paladin', 'assets/codex/classes2/paladin/paladin.png', isHybrid: true),
      ]),
      _TierRow(8, 175, [_ClassNode('Atlas Vanguard', 'assets/codex/classes2/atlas_vanguard/atlas_vanguard.png')]),
      _TierRow(9, 200, [
        _ClassNode('Titanguard', 'assets/codex/classes2/titanguard/titanguard.png'),
        _ClassNode('Titanguard Hercules', 'assets/codex/classes2/titanguard_hercules/titanguard_hercules.png'),
        _ClassNode('Titanguard Ursa', 'assets/codex/classes2/titanguard_ursa/titanguard_ursa.png'),
      ]),
      _TierRow(10, 225, [
        _ClassNode('Gilgamesh', 'assets/codex/classes2/gilgamesh/gilgamesh.png'),
        _ClassNode('Gilgamesh Hercules', 'assets/codex/classes2/gilgamesh_hercules/gilgamesh_hercules.png'),
        _ClassNode('Gilgamesh Ursa', 'assets/codex/classes2/gilgamesh_ursa/gilgamesh_ursa.png'),
      ]),
    ],
  ),
  _ClassFamily(
    name: 'Omnimancy',
    pathEs: 'Senda del Mago',
    pathEn: 'Path of the Mage',
    color: Color(0xFF7C3AED),
    tiers: [
      _TierRow(1, 1, [_ClassNode('Mage', 'assets/codex/classes2/mage/mage.png')]),
      _TierRow(2, 25, [_ClassNode('Archmage', 'assets/codex/classes2/archmage/archmage.png')]),
      _TierRow(3, 50, [_ClassNode('Court Mage', 'assets/codex/classes2/court_mage/court_mage.png')]),
      _TierRow(4, 75, [
        _ClassNode('Spellsword', 'assets/codex/classes2/spellsword/spellsword.png', isHybrid: true),
        _ClassNode('Mystic', 'assets/codex/classes2/mystic/mystic.png', isHybrid: true),
      ]),
      _TierRow(5, 100, [_ClassNode('Druid', 'assets/codex/classes2/druid/druid.png')]),
      _TierRow(6, 125, [_ClassNode('Spellweaver', 'assets/codex/classes2/spellweaver/spellweaver.png')]),
      _TierRow(7, 150, [_ClassNode('Archdruid', 'assets/codex/classes2/archdruid/archdruid.png')]),
      _TierRow(8, 175, [_ClassNode('Nekromancer', 'assets/codex/classes2/nekromancer/nekromancer.png')]),
      _TierRow(9, 200, [
        _ClassNode('Omnimancer', 'assets/codex/classes2/omnimancer/omnimancer.png'),
        _ClassNode('Omnimancer Ara', 'assets/codex/classes2/omnimancer_ara/omnimancer_ara.png'),
      ]),
      _TierRow(10, 225, [
        _ClassNode('Heretic', 'assets/codex/classes2/heretic/heretic.png'),
        _ClassNode('Heretic Ara', 'assets/codex/classes2/heretic_ara/heretic_ara.png'),
        _ClassNode('Heretic Corvus', 'assets/codex/classes2/heretic_corvus/heretic_corvus.png'),
      ]),
    ],
  ),
  _ClassFamily(
    name: 'Shadowmancy',
    pathEs: 'Senda del Ladrón',
    pathEn: 'Path of the Thief',
    color: Color(0xFFA855F7),
    tiers: [
      _TierRow(1, 1, [_ClassNode('Thief', 'assets/codex/classes2/thief/thief.png')]),
      _TierRow(2, 25, [_ClassNode('Strider', 'assets/codex/classes2/strider/strider.png')]),
      _TierRow(3, 50, [_ClassNode('Shadowmaker', 'assets/codex/classes2/shadowmaker/shadowmaker.png')]),
      _TierRow(5, 100, [_ClassNode('Majestic', 'assets/codex/classes2/majestic/majestic.png')]),
      _TierRow(6, 125, [_ClassNode('Shadowmancer', 'assets/codex/classes2/shadowmancer/shadowmancer.png')]),
      _TierRow(8, 175, [_ClassNode('Arcanic', 'assets/codex/classes2/arcanic/arcanic.png')]),
      _TierRow(9, 200, [
        _ClassNode('Nyx', 'assets/codex/classes2/nyx/nyx.png'),
        _ClassNode('Nyx Corvus', 'assets/codex/classes2/nyx_corvus/nyx_corvus.png'),
      ]),
      _TierRow(10, 225, [
        _ClassNode('Realmshifter', 'assets/codex/classes2/realmshifter/realmshifter.png'),
        _ClassNode('Realmshifter Corvus', 'assets/codex/classes2/realmshifter_corvus/realmshifter_corvus.png'),
        _ClassNode('Realmshifter Dorado', 'assets/codex/classes2/realmshifter_dorado/realmshifter_dorado.png'),
      ]),
    ],
  ),
  _ClassFamily(
    name: 'Summoner & Valhallan',
    pathEs: 'Senda del Invocador y Bestias',
    pathEn: 'Path of Summoner & Valhallan',
    color: Color(0xFF10B981),
    tiers: [
      _TierRow(7, 150, [
        _ClassNode('Attuner', 'assets/codex/classes2/attuner/attuner.png'),
        _ClassNode('Dragon Knight / Freyr', 'assets/codex/classes2/freyr/freyr.png'),
      ]),
      _TierRow(8, 175, [_ClassNode('Grand Attuner', 'assets/codex/classes2/grand_attuner/grand_attuner.png')]),
      _TierRow(9, 200, [
        _ClassNode('Summoner', 'assets/codex/classes2/summoner/summoner.png'),
        _ClassNode('Bahamut', 'assets/codex/classes2/bahamut/bahamut.png'),
      ]),
      _TierRow(10, 225, [
        _ClassNode('Grand Summoner', 'assets/codex/classes2/grand_summoner/grand_summoner.png'),
        _ClassNode('Beowulf', 'assets/codex/classes2/beowulf/beowulf.png'),
        _ClassNode('Deity', 'assets/codex/classes2/deity/deity.png'),
      ]),
    ],
  ),
];

class CodexClassesScreen extends ConsumerStatefulWidget {
  const CodexClassesScreen({super.key});

  @override
  ConsumerState<CodexClassesScreen> createState() => _CodexClassesScreenState();
}

class _CodexClassesScreenState extends ConsumerState<CodexClassesScreen> {
  int _familyIndex = 0;

  @override
  Widget build(BuildContext context) {
    final codex = context.codex;
    final isEs = ref.watch(settingsProvider).isEs;
    final fam = _classFamilies[_familyIndex];

    return CodexBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: codex.toolbarBg,
          foregroundColor: codex.gold,
          title: Text(
            isEs ? 'ÁRBOL DE CLASES' : 'CLASS PROGRESSION TREE',
            style: const TextStyle(fontFamily: 'Cinzel', fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        body: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                itemCount: _classFamilies.length,
                itemBuilder: (_, i) {
                  final f = _classFamilies[i];
                  final sel = i == _familyIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.name),
                      selected: sel,
                      selectedColor: f.color.withValues(alpha: 0.25),
                      side: BorderSide(color: sel ? f.color : codex.lineColor),
                      onSelected: (_) => setState(() => _familyIndex = i),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${fam.name} — ${isEs ? fam.pathEs : fam.pathEn}',
                            style: TextStyle(
                              fontFamily: 'Cinzel',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: fam.color,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...fam.tiers.map((tierRow) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: codex.boxBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: codex.lineColor),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 68,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '★${tierRow.tier}',
                                          style: TextStyle(
                                            fontFamily: 'Cinzel',
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: codex.goldBright,
                                          ),
                                        ),
                                        Text(
                                          'Nv.${tierRow.level}',
                                          style: TextStyle(color: codex.textMuted, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: tierRow.classes.map((cls) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: codex.pillBg,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: cls.isHybrid ? fam.color : codex.lineColor,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              OrnaSprite(
                                                path: cls.sprite,
                                                size: 26,
                                                fallbackIcon: Icons.shield_outlined,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                cls.name,
                                                style: TextStyle(
                                                  color: codex.textLight,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
