import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';
import 'data/models.dart';
import 'data/api_models.dart';
import 'services/api_client.dart';
import 'screens/portfolio_screen.dart';
import 'screens/asset_detail_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/news_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppTokens.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const ServetApp());
}

class ServetApp extends StatelessWidget {
  const ServetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Servet',
      debugShowCheckedModeBanner: false,
      theme: AppTokens.theme(context),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  Holding? _openAsset;
  bool _privacy = false;
  int _portfolioKey = 0;

  void _switchTab(int i) {
    setState(() { _tab = i; _openAsset = null; });
  }

  void _refreshPortfolio() {
    setState(() => _portfolioKey++);
  }

  Future<void> _openAddAsset() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddAssetSheet(),
    );
    if (added == true) _refreshPortfolio();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_openAsset != null && _tab == 0) {
      body = AssetDetailScreen(
        asset: _openAsset!,
        onBack: () => setState(() => _openAsset = null),
        onPortfolioChanged: _refreshPortfolio,
        privacy: _privacy,
      );
    } else {
      body = switch (_tab) {
        0 => PortfolioScreen(key: ValueKey(_portfolioKey), privacy: _privacy, onOpenAsset: (h) => setState(() => _openAsset = h)),
        1 => GoalsScreen(privacy: _privacy),
        2 => const NewsScreen(),
        _ => ProfileScreen(privacy: _privacy, onPrivacyChanged: (v) => setState(() => _privacy = v)),
      };
    }

    return Scaffold(
      backgroundColor: AppTokens.bg,
      body: Stack(children: [
        SafeArea(bottom: false, child: body),
        // Floating bottom tab bar
        Positioned(
          left: 18, right: 18, bottom: 22,
          child: _TabBar(
            tab: _tab,
            accent: AppTokens.accent,
            onChanged: _switchTab,
          ),
        ),
        // FAB — varlık ekle
        if (_tab == 0 && _openAsset == null)
          Positioned(
            right: 18,
            bottom: 22 + 64 + 12,
            child: GestureDetector(
              onTap: _openAddAsset,
              child: Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: AppTokens.accent,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppTokens.accent.withValues(alpha: 0.35), blurRadius: 20, offset: const Offset(0, 6))],
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.add_rounded, color: AppTokens.bg, size: 26),
              ),
            ),
          ),
        // Sync indicator top right
        if (_tab == 0 && _openAsset == null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 18,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
              decoration: BoxDecoration(
                color: const Color(0x0FFFFFFF),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppTokens.border),
              ),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                _Dot(color: AppTokens.accent),
                SizedBox(width: 6),
                Text('Senkron', style: TextStyle(
                  color: AppTokens.textMute, fontSize: 11, fontWeight: FontWeight.w500,
                )),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _AddAssetSheet extends StatefulWidget {
  const _AddAssetSheet();

  @override
  State<_AddAssetSheet> createState() => _AddAssetSheetState();
}

class _AddAssetSheetState extends State<_AddAssetSheet> {
  final _api = ApiClient();
  final _amountController = TextEditingController();
  final _buyPriceController = TextEditingController();
  late Future<List<AssetItem>> _assetsFuture;
  AssetItem? _selected;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _assetsFuture = _api.getAssets();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _buyPriceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    final buyPrice = double.tryParse(_buyPriceController.text.replaceAll(',', '.'));
    if (_selected == null || amount == null || amount <= 0 || buyPrice == null || buyPrice <= 0) {
      setState(() => _error = 'Lütfen varlık seçin, miktar ve alış fiyatı girin.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      await _api.addAsset(assetId: _selected!.id, amount: amount, buyPrice: buyPrice);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() { _saving = false; _error = 'Eklenemedi: $e'; });
    }
  }

  String _typeLabel(AssetType t) => switch (t) {
    AssetType.currency      => 'Döviz',
    AssetType.crypto        => 'Kripto',
    AssetType.stock         => 'Hisse',
    AssetType.preciousMetal => 'Kıymetli Maden',
  };

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTokens.borderStrong),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Handle
        Center(child: Container(
          width: 36, height: 4,
          decoration: BoxDecoration(color: AppTokens.border, borderRadius: BorderRadius.circular(999)),
        )),
        const SizedBox(height: 20),
        const Text('Varlık Ekle', style: TextStyle(
          color: AppTokens.text, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.3,
        )),
        const SizedBox(height: 20),

        // Varlık seçimi
        const Text('Varlık', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim)),
        const SizedBox(height: 8),
        FutureBuilder<List<AssetItem>>(
          future: _assetsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppTokens.accent)),
              ));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Text('Varlıklar yüklenemedi.', style: TextStyle(color: AppTokens.danger, fontSize: 13));
            }
            final assets = snapshot.data!;
            return Container(
              decoration: BoxDecoration(
                color: AppTokens.surface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTokens.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<AssetItem>(
                  value: _selected,
                  isExpanded: true,
                  dropdownColor: AppTokens.surface2,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  borderRadius: BorderRadius.circular(14),
                  hint: const Text('Seçin…', style: TextStyle(color: AppTokens.textDim, fontSize: 14)),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTokens.textMute, size: 20),
                  items: assets.map((a) => DropdownMenuItem(
                    value: a,
                    child: Row(children: [
                      Expanded(child: Text(a.name, style: const TextStyle(color: AppTokens.text, fontSize: 14))),
                      Text(_typeLabel(a.type), style: const TextStyle(color: AppTokens.textDim, fontSize: 11)),
                    ]),
                  )).toList(),
                  onChanged: (v) => setState(() => _selected = v),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        // Miktar + Alış Fiyatı yan yana
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Miktar', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim)),
            const SizedBox(height: 8),
            _NumberInput(controller: _amountController, hint: '0.00'),
          ])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Alış Fiyatı (₺)', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim)),
            const SizedBox(height: 8),
            _NumberInput(controller: _buyPriceController, hint: '0.00'),
          ])),
        ]),

        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: AppTokens.danger, fontSize: 12)),
        ],

        const SizedBox(height: 20),

        // Kaydet butonu
        GestureDetector(
          onTap: _saving ? null : _save,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: _saving ? AppTokens.accentSoft : AppTokens.accent,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppTokens.bg))
                : const Text('Kaydet', style: TextStyle(
                    color: AppTokens.bg, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.2,
                  )),
          ),
        ),
      ]),
    );
  }
}

class _NumberInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _NumberInput({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppTokens.surface2,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppTokens.border),
    ),
    child: TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: AppTokens.text, fontSize: 14),
      cursorColor: AppTokens.accent,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppTokens.textDim),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    ),
  );
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});
  @override
  Widget build(BuildContext context) => Container(
    width: 6, height: 6,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _TabBar extends StatelessWidget {
  final int tab;
  final Color accent;
  final ValueChanged<int> onChanged;
  const _TabBar({required this.tab, required this.accent, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final items = const [
      (label: 'Portföy',  icon: Icons.bar_chart_rounded),
      (label: 'Hedefler', icon: Icons.adjust_rounded),
      (label: 'Haberler', icon: Icons.article_outlined),
      (label: 'Profil',   icon: Icons.person_outline_rounded),
    ];
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xD9141414),  // 0.85 alpha
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTokens.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 32, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(child: GestureDetector(
            onTap: () => onChanged(i),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(
                color: tab == i ? const Color(0x0FFFFFFF) : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(items[i].icon, size: 18,
                  color: tab == i ? accent : AppTokens.textDim),
                const SizedBox(height: 3),
                Text(items[i].label, style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.2,
                  color: tab == i ? AppTokens.text : AppTokens.textDim,
                )),
              ]),
            ),
          )),
      ]),
    );
  }
}
