import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:macaron_girlfriend_run/data/audio_service.dart';
import 'package:macaron_girlfriend_run/data/save_service.dart';
import 'package:macaron_girlfriend_run/data/shop_catalog.dart';
import 'package:macaron_girlfriend_run/theme/keepsake.dart';
import 'package:macaron_girlfriend_run/ui/menu_page.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  bool _wearing = false;
  final _save = SaveService.instance;

  @override
  Widget build(BuildContext context) {
    final owned = _save.ownedCosmeticIds;
    final equipped = _save.equippedCosmeticId;
    return MenuPage(
      title: '糖果商店',
      summary: '糖果   ${_save.walletCoins}',
      children: [
        for (final item in ShopCatalog.items)
          _outfit(item, owned.contains(item.id), equipped == item.id),
      ],
    );
  }

  Widget _outfit(CosmeticItem item, bool owned, bool active) => Container(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Keepsake.line)),
    ),
    padding: const EdgeInsets.symmetric(vertical: 15),
    child: Row(
      children: [
        _swatch(item),
        const SizedBox(width: 17),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(item.desc, style: const TextStyle(fontSize: 13, color: Keepsake.muted)),
            ],
          ),
        ),
        if (!owned) Text('${item.price} 颗', style: const TextStyle(color: Keepsake.rose)),
        const SizedBox(width: 15),
        CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          color: owned ? Keepsake.ink : Keepsake.rose,
          disabledColor: const Color(0xffe8e7df),
          borderRadius: BorderRadius.circular(8),
          onPressed: active || _wearing ? null : () => _wear(item, owned),
          child: Text(
            active
                ? '穿戴中'
                : owned
                ? '穿上'
                : '兑换',
            style: TextStyle(
              color: active || _wearing ? Keepsake.ink : Colors.white,
              fontSize: 14,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _swatch(CosmeticItem item) {
    final icon = switch (item.id) {
      'ribbon' => CupertinoIcons.gift,
      'mint_trail' => CupertinoIcons.wind,
      'crown' => CupertinoIcons.burst,
      'lilac_glow' => CupertinoIcons.circle_grid_hex,
      'sparkle_shoes' => CupertinoIcons.sparkles,
      'strawberry_cape' => CupertinoIcons.flag,
      'pea_buddy' => CupertinoIcons.leaf_arrow_circlepath,
      'sunflower_buddy' => CupertinoIcons.sun_max,
      _ => CupertinoIcons.heart,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: item.accent.withValues(alpha: .37),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(icon, size: 23, color: Keepsake.ink),
      ),
    );
  }

  Future<void> _wear(CosmeticItem item, bool owned) async {
    if (_wearing) return;
    setState(() => _wearing = true);
    try {
      await AudioService.instance.click();
      if (!mounted) return;
      if (owned || await _save.purchaseCosmetic(item.id)) {
        await _save.equipCosmetic(item.id);
      } else if (mounted) {
        await showCupertinoDialog<void>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('糖果不够'),
            content: const Text('再去闯关攒一点吧'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('好'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _wearing = false);
    }
  }
}
