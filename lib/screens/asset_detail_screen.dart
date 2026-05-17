import 'package:flutter/material.dart';
import '../theme.dart';
import '../data/models.dart';
import '../widgets/primitives.dart';
import '../widgets/line_chart.dart';
import '../widgets/holding_row.dart';
import '../services/api_client.dart';
import '../data/api_models.dart';

class AssetDetailScreen extends StatefulWidget {
  final Holding asset;
  final VoidCallback onBack;
  final VoidCallback onPortfolioChanged;
  final bool privacy;
  const AssetDetailScreen({super.key, required this.asset, required this.onBack, required this.onPortfolioChanged, required this.privacy});

  @override
  State<AssetDetailScreen> createState() => _AssetDetailScreenState();
}

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  String _range = '1Y';

  @override
  Widget build(BuildContext context) {
    final h = widget.asset;
    const series = <double>[];
    final gain = h.gain;
    final gainPct = h.gainPct;
    final platformName = h.platform.isEmpty ? '—' : h.platform;
    final valueStr = Fmt.tryStr(h.value);
    final gainStr = Fmt.tryStr(gain, sign: true);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Back
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onBack,
            icon: const Text('‹', style: TextStyle(color: AppTokens.textMute, fontSize: 22, height: 1)),
            label: const Text('Portföy', style: TextStyle(color: AppTokens.textMute, fontSize: 14)),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
          ),
        ),
        const SizedBox(height: 14),

        // Identity
        Row(children: [
          SAssetIcon(symbol: h.symbol, klass: h.klass, size: 52),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(h.symbol, style: const TextStyle(
                color: AppTokens.text, fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.5,
              )),
              const SizedBox(width: 8),
              SPill(label: h.sub),
            ]),
            const SizedBox(height: 4),
            Text(h.name, style: const TextStyle(color: AppTokens.textMute, fontSize: 13)),
          ])),
        ]),
        const SizedBox(height: 22),

        // Value
        const Text('TOPLAM DEĞER', style: TextStyle(
          fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim,
        )),
        const SizedBox(height: 6),
        Text(widget.privacy ? Fmt.mask(valueStr) : valueStr, style: const TextStyle(
          color: AppTokens.text, fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.2, height: 1,
          fontFeatures: [FontFeature.tabularFigures()],
        )),
        const SizedBox(height: 8),
        Row(children: [
          SDelta(value: gainPct, size: 13),
          const SizedBox(width: 10),
          Text(widget.privacy ? Fmt.mask(gainStr) : '$gainStr toplam', style: const TextStyle(
            color: AppTokens.textMute, fontSize: 13,
            fontFeatures: [FontFeature.tabularFigures()],
          )),
        ]),
        const SizedBox(height: 18),

        SLineChart(data: series, color: gainPct < 0 ? AppTokens.danger : AppTokens.accent),
        const SizedBox(height: 14),
        SRangeSelector(
          ranges: const ['1A', '1Y', '5Y', 'TÜM'],
          value: _range,
          onChange: (v) => setState(() => _range = v),
        ),
        const SizedBox(height: 28),

        const SSectionLabel(label: 'Pozisyon'),
        SCard(padding: EdgeInsets.zero, child: Column(children: [
          _DetailRow(label: 'Adet / Miktar',
            value: '${Fmt.num1(h.qty, h.qty < 10 ? 3 : 0)} ${_unit(h.klass, h.symbol)}',
          ),
          _DetailRow(label: 'Ortalama Maliyet',
            value: widget.privacy ? Fmt.mask(Fmt.tryStr(h.costAvg, decimals: 2)) : Fmt.tryStr(h.costAvg, decimals: 2),
          ),
          _DetailRow(label: 'Toplam Maliyet',
            value: widget.privacy ? Fmt.mask(Fmt.tryStr(h.qty * h.costAvg)) : Fmt.tryStr(h.qty * h.costAvg),
          ),
          _DetailRow(label: 'Güncel Fiyat',
            value: widget.privacy ? Fmt.mask(Fmt.tryStr(h.price, decimals: 2)) : Fmt.tryStr(h.price, decimals: 2),
          ),
          _DetailRow(label: 'Kâr / Zarar',
            value: widget.privacy ? Fmt.mask(gainStr) : gainStr,
            color: gain >= 0 ? AppTokens.accent : AppTokens.danger,
          ),
          _DetailRow(label: 'Bağlı Platform', value: platformName, isLast: true),
        ])),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _ActionButton(
            label: 'Alım Yap',
            color: AppTokens.accent,
            onTap: () async {
              final bought = await showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _BuyMoreSheet(holding: h),
              );
              if (bought == true) {
                widget.onPortfolioChanged();
                widget.onBack();
              }
            },
          )),
          const SizedBox(width: 10),
          Expanded(child: _ActionButton(
            label: 'Sat',
            color: AppTokens.danger,
            onTap: () async {
              final sold = await showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _SellSheet(holding: h),
              );
              if (sold == true) {
                widget.onPortfolioChanged();
                widget.onBack();
              }
            },
          )),
        ]),

        const SizedBox(height: 28),
        const SSectionLabel(label: 'Notlarım'),
        SCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_noteFor(h.klass), style: const TextStyle(
            color: AppTokens.textMute, fontSize: 13, height: 1.55, fontStyle: FontStyle.italic,
          )),
          const SizedBox(height: 12),
          Container(height: 1, color: AppTokens.border),
          const SizedBox(height: 12),
          const Text('Son güncelleme: 14 Mart 2026',
            style: TextStyle(color: AppTokens.textDim, fontSize: 11)),
        ])),

        const SizedBox(height: 28),
        const SSectionLabel(label: 'İşlem Geçmişi'),
        FutureBuilder<List<TransactionItem>>(
          future: ApiClient().getTransactions(h.portfolioItemId),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const SCard(child: Center(child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppTokens.accent)),
              )));
            }
            final txns = snap.data ?? [];
            if (txns.isEmpty) {
              return SCard(padding: EdgeInsets.zero, child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('Henüz işlem yok', style: TextStyle(color: AppTokens.textDim, fontSize: 13))),
              ));
            }
            return SCard(padding: EdgeInsets.zero, child: Column(children: [
              for (var i = 0; i < txns.length; i++)
                _TransactionRow(txn: txns[i], isLast: i == txns.length - 1),
            ]));
          },
        ),
      ]),
    );
  }

  String _unit(String klass, String symbol) {
    if (klass == 'crypto' || klass == 'fx' || klass == 'cash') return symbol;
    return 'adet';
  }

  String _noteFor(String klass) => switch (klass) {
    'crypto' => '"En az 4 yıl tutma" planı. Halving sonrası kademeli ekleme. Aylık DCA: 5.000 ₺.',
    'gold'   => 'Portföy sigortası. %14 hedef ağırlık; rebalance yılda 1 kez.',
    'cash'   => 'Kasada saklanıyor. Acil fon yedeği — satılmayacak.',
    _        => 'Uzun vadeli temettü stratejisi. Hedef tutma süresi: 10+ yıl.',
  };
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionButton({required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      alignment: Alignment.center,
      child: Text(label, style: TextStyle(
        color: color, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.2,
      )),
    ),
  );
}

class _BuyMoreSheet extends StatefulWidget {
  final Holding holding;
  const _BuyMoreSheet({required this.holding});

  @override
  State<_BuyMoreSheet> createState() => _BuyMoreSheetState();
}

class _BuyMoreSheetState extends State<_BuyMoreSheet> {
  final _api = ApiClient();
  final _amountController = TextEditingController();
  final _buyPriceController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    _buyPriceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    final buyPrice = _buyPriceController.text.trim().isEmpty
        ? null
        : double.tryParse(_buyPriceController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Geçerli bir miktar girin.');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      await _api.buyMore(portfolioItemId: widget.holding.portfolioItemId, amount: amount, buyPrice: buyPrice);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() { _saving = false; _error = 'Alım yapılamadı: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final h = widget.holding;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTokens.borderStrong),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(
          width: 36, height: 4,
          decoration: BoxDecoration(color: AppTokens.border, borderRadius: BorderRadius.circular(999)),
        )),
        const SizedBox(height: 20),
        Row(children: [
          SAssetIcon(symbol: h.symbol, klass: h.klass, size: 36),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Alım Yap · ${h.symbol}', style: const TextStyle(
              color: AppTokens.text, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.3,
            )),
            Text('Mevcut: ${Fmt.num1(h.qty, h.qty < 10 ? 4 : 2)} · Ort. ${Fmt.tryStr(h.costAvg, decimals: 2)}',
              style: const TextStyle(color: AppTokens.textMute, fontSize: 12)),
          ]),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Miktar', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim)),
            const SizedBox(height: 8),
            _SheetInput(controller: _amountController, hint: '0.00'),
          ])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Alış Fiyatı (opsiyonel)', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim)),
            const SizedBox(height: 8),
            _SheetInput(controller: _buyPriceController, hint: Fmt.tryStr(h.costAvg, decimals: 2)),
          ])),
        ]),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: AppTokens.danger, fontSize: 12)),
        ],
        const SizedBox(height: 20),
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
                : const Text('Alım Yap', style: TextStyle(
                    color: AppTokens.bg, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.2,
                  )),
          ),
        ),
      ]),
    );
  }
}

class _SellSheet extends StatefulWidget {
  final Holding holding;
  const _SellSheet({required this.holding});

  @override
  State<_SellSheet> createState() => _SellSheetState();
}

class _SellSheetState extends State<_SellSheet> {
  final _api = ApiClient();
  final _amountController = TextEditingController();
  final _sellPriceController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    _sellPriceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    final sellPrice = _sellPriceController.text.trim().isEmpty
        ? null
        : double.tryParse(_sellPriceController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Geçerli bir miktar girin.');
      return;
    }
    if (amount > widget.holding.qty) {
      setState(() => _error = 'Mevcut miktardan fazla satamazsın (${Fmt.num1(widget.holding.qty, 4)}).');
      return;
    }
    setState(() { _saving = true; _error = null; });
    try {
      await _api.sellAsset(portfolioItemId: widget.holding.portfolioItemId, amount: amount, sellPrice: sellPrice);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() { _saving = false; _error = 'Satış yapılamadı: $e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final h = widget.holding;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTokens.borderStrong),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(
          width: 36, height: 4,
          decoration: BoxDecoration(color: AppTokens.border, borderRadius: BorderRadius.circular(999)),
        )),
        const SizedBox(height: 20),
        Row(children: [
          SAssetIcon(symbol: h.symbol, klass: h.klass, size: 36),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Sat · ${h.symbol}', style: const TextStyle(
              color: AppTokens.text, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -0.3,
            )),
            Text('Mevcut: ${Fmt.num1(h.qty, h.qty < 10 ? 4 : 2)} · Ort. ${Fmt.tryStr(h.costAvg, decimals: 2)}',
              style: const TextStyle(color: AppTokens.textMute, fontSize: 12)),
          ]),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Satış Miktarı', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim)),
            const SizedBox(height: 8),
            _SheetInput(controller: _amountController, hint: '0.00'),
          ])),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Satış Fiyatı (opsiyonel)', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500, color: AppTokens.textDim)),
            const SizedBox(height: 8),
            _SheetInput(controller: _sellPriceController, hint: Fmt.tryStr(h.price, decimals: 2)),
          ])),
        ]),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(color: AppTokens.danger, fontSize: 12)),
        ],
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _saving ? null : _save,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: _saving ? AppTokens.danger.withValues(alpha: 0.12) : AppTokens.danger,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppTokens.bg))
                : const Text('Sat', style: TextStyle(
                    color: AppTokens.bg, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.2,
                  )),
          ),
        ),
      ]),
    );
  }
}

class _SheetInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _SheetInput({required this.controller, required this.hint});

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

class _TransactionRow extends StatelessWidget {
  final TransactionItem txn;
  final bool isLast;
  const _TransactionRow({required this.txn, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final isBuy = txn.type == TransactionType.buy;
    final color = isBuy ? AppTokens.accent : AppTokens.danger;
    final label = isBuy ? 'Alım' : 'Satış';
    final dateStr = '${txn.date.day.toString().padLeft(2, '0')}.${txn.date.month.toString().padLeft(2, '0')}.${txn.date.year}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppTokens.border)),
      ),
      child: Row(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Icon(isBuy ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$label · ${Fmt.num1(txn.amount, txn.amount < 10 ? 4 : 2)} ${txn.symbol}',
            style: const TextStyle(color: AppTokens.text, fontSize: 13, fontWeight: FontWeight.w500)),
          Text('$dateStr · ${Fmt.tryStr(txn.price, decimals: 2)} birim fiyat',
            style: const TextStyle(color: AppTokens.textMute, fontSize: 11)),
        ])),
        Text(Fmt.tryStr(txn.totalValue),
          style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final Color? color;
  final bool isLast;
  const _DetailRow({required this.label, required this.value, this.color, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppTokens.border)),
      ),
      child: Row(children: [
        Text(label, style: const TextStyle(color: AppTokens.textMute, fontSize: 13)),
        const Spacer(),
        Text(value, style: TextStyle(
          color: color ?? AppTokens.text, fontSize: 14, fontWeight: FontWeight.w500,
          fontFeatures: const [FontFeature.tabularFigures()],
        )),
      ]),
    );
  }
}
