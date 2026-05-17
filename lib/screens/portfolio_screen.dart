import 'package:flutter/material.dart';
import '../theme.dart';
import '../data/models.dart';
import '../data/api_models.dart';
import '../widgets/primitives.dart';
import '../widgets/line_chart.dart';
import '../widgets/holding_row.dart';
import '../services/api_client.dart';
import '../data/api_models.dart';

class PortfolioScreen extends StatefulWidget {
  final void Function(Holding) onOpenAsset;
  final bool privacy;
  const PortfolioScreen({super.key, required this.onOpenAsset, required this.privacy});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  String _range = '1Y';
  bool _showAll = false;
  final _apiClient = ApiClient();
  late Future<List<Holding>> _portfolioFuture;
  late Future<PortfolioSummary> _summaryFuture;

  @override
  void initState() {
    super.initState();
    _portfolioFuture = _fetchPortfolio();
    _summaryFuture = _apiClient.getSummary();
  }

  Future<List<Holding>> _fetchPortfolio() async {
    final items = await _apiClient.getPortfolio();
    return items.map(_toHolding).toList();
  }

  Future<void> _onRefresh() async {
    setState(() {
      _portfolioFuture = _fetchPortfolio();
      _summaryFuture = _apiClient.getSummary();
    });
    await Future.wait([_portfolioFuture, _summaryFuture]);
  }

  Holding _toHolding(PortfolioItem item) {
    final klass = switch (item.type) {
      AssetType.currency      => 'fx',
      AssetType.crypto        => 'crypto',
      AssetType.stock         => 'stocks',
      AssetType.preciousMetal => 'gold',
    };
    return Holding(
      id: item.symbol,
      portfolioItemId: item.id,
      symbol: item.symbol,
      name: item.name,
      klass: klass,
      sub: '',
      platform: '',
      qty: item.amount,
      price: item.currentPrice,
      value: item.totalValue,
      costAvg: item.buyPrice,
      change1d: 0.0,
      change1y: 0.0,
    );
  }

  // Güncel holding değerlerinden varlık sınıfı bazında allocation hesaplar.
  List<Allocation> _calcAllocations(List<Holding> liveHoldings) {
    final total = liveHoldings.fold(0.0, (s, h) => s + h.value);
    if (total == 0) return [];

    final Map<String, double> byClass = {};
    for (final h in liveHoldings) {
      byClass[h.klass] = (byClass[h.klass] ?? 0) + h.value;
    }

    const labels = {
      'stocks': 'Hisse Senetleri',
      'crypto': 'Kripto',
      'fx':     'Döviz',
      'gold':   'Altın & Emtia',
      'cash':   'Yastık Altı',
    };

    return byClass.entries
        .where((e) => labels.containsKey(e.key))
        .map((e) => Allocation(e.key, labels[e.key]!, e.value, e.value / total * 100))
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Holding>>(
      future: _portfolioFuture,
      builder: (context, snapshot) {
        final liveHoldings = snapshot.data ?? [];

        final total = liveHoldings.fold(0.0, (s, h) => s + h.value);
        final liveAllocations = liveHoldings.isEmpty
            ? <Allocation>[]
            : _calcAllocations(liveHoldings);

        const series = <double>[];
        const rPct = 0.0;
        const rAmt = 0.0;

        final totalStr = Fmt.tryStr(total);
        final amtStr = Fmt.tryStr(rAmt, sign: true);

        return RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppTokens.accent,
          backgroundColor: AppTokens.surface,
          child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Hero
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 22),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('TOPLAM SERVET', style: TextStyle(
                  fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w500,
                  color: AppTokens.textDim,
                )),
                const SizedBox(height: 8),
                Text(widget.privacy ? Fmt.mask(totalStr) : totalStr,
                  style: Theme.of(context).textTheme.displayLarge),
                const SizedBox(height: 12),
                Row(children: [
                  SDelta(value: rPct, size: 14),
                  const SizedBox(width: 10),
                  Text(widget.privacy ? Fmt.mask(amtStr) : amtStr,
                    style: const TextStyle(color: AppTokens.textMute, fontSize: 13,
                      fontFeatures: [FontFeature.tabularFigures()])),
                  const SizedBox(width: 8),
                  Text('· $_range', style: const TextStyle(color: AppTokens.textDim, fontSize: 13)),
                  if (snapshot.connectionState == ConnectionState.waiting) ...[
                    const SizedBox(width: 8),
                    const SizedBox(
                      width: 10, height: 10,
                      child: CircularProgressIndicator(strokeWidth: 1.5, color: AppTokens.textDim),
                    ),
                  ],
                  if (snapshot.hasError) ...[
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Portföy alınamadı: ${snapshot.error}',
                      child: const Icon(Icons.warning_amber_rounded, size: 14, color: AppTokens.danger),
                    ),
                  ],
                ]),
              ]),
            ),
            SLineChart(data: series, color: AppTokens.accent),
            const SizedBox(height: 16),
            SRangeSelector(
              ranges: const ['1A', '1Y', '5Y', 'TÜM'],
              value: _range,
              onChange: (v) => setState(() => _range = v),
            ),
            const SizedBox(height: 28),

            FutureBuilder<PortfolioSummary>(
              future: _summaryFuture,
              builder: (context, snap) => _TrioStats(privacy: widget.privacy, summary: snap.data),
            ),

            const SizedBox(height: 28),
            const SSectionLabel(label: 'Varlık Dağılımı', right: '5 sınıf'),
            SCard(child: _AllocationContent(privacy: widget.privacy, allocations: liveAllocations)),

            const SizedBox(height: 28),
            SSectionLabel(label: 'Varlıklarım', right: '${liveHoldings.length} varlık'),
            SCard(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(children: [
                for (final h in _showAll ? liveHoldings : liveHoldings.take(8))
                  SHoldingRow(h: h, privacy: widget.privacy, onTap: () => widget.onOpenAsset(h)),
                GestureDetector(
                  onTap: () => setState(() => _showAll = !_showAll),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Center(child: Text(
                      _showAll ? 'Daha az göster' : 'Tümünü gör (${liveHoldings.length})',
                      style: const TextStyle(color: AppTokens.accent, fontSize: 13, fontWeight: FontWeight.w500),
                    )),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 28),
            const SSectionLabel(label: 'Son İşlemler', right: 'Son 2 hafta'),
            SCard(padding: EdgeInsets.zero, child: const _ActivityList()),
          ]),
          ),
        );
      },
    );
  }
}

class _TrioStats extends StatelessWidget {
  final bool privacy;
  final PortfolioSummary? summary;
  const _TrioStats({required this.privacy, this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final costStr = s == null ? '—' : Fmt.tryStr(s.totalCostBasis, compact: true);
    final pnlStr  = s == null ? '—' : Fmt.tryStr(s.netProfitLoss, sign: true, compact: true);
    final retStr  = s == null ? '—' : Fmt.pct(s.returnPercent);
    final isPnlPos = s != null && s.netProfitLoss >= 0;

    final items = [
      ('MALİYET',    costStr, false),
      ('NET KAZANÇ', pnlStr,  s != null),
      ('GETİRİ %',   retStr,  s != null),
    ];
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTokens.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Row(children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(child: Container(
              color: AppTokens.surface,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(items[i].$1, style: const TextStyle(
                  fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w500,
                  color: AppTokens.textDim,
                )),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(privacy ? Fmt.mask(items[i].$2) : items[i].$2,
                    style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500,
                      color: items[i].$3
                          ? (isPnlPos ? AppTokens.accent : AppTokens.danger)
                          : AppTokens.text,
                      letterSpacing: -0.3,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )),
                ),
              ]),
            )),
            if (i < items.length - 1) Container(width: 1, height: 56, color: AppTokens.border),
          ],
        ]),
      ),
    );
  }
}

class _AllocationContent extends StatelessWidget {
  final bool privacy;
  final List<Allocation> allocations;
  const _AllocationContent({required this.privacy, required this.allocations});

  @override
  Widget build(BuildContext context) {
    Color colorFor(String id) => switch (id) {
      'stocks' => AppTokens.cStocks,
      'crypto' => AppTokens.cCrypto,
      'fx'     => AppTokens.cFx,
      'gold'   => AppTokens.cGold,
      _        => AppTokens.cCash,
    };
    return Column(children: [
      SStackedBar(items: [
        for (final a in allocations) (id: a.id, pct: a.pct, color: colorFor(a.id))
      ]),
      const SizedBox(height: 18),
      for (final a in allocations) Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(
            color: colorFor(a.id), borderRadius: BorderRadius.circular(2),
          )),
          const SizedBox(width: 12),
          Expanded(child: Text(a.label, style: const TextStyle(color: AppTokens.text, fontSize: 13))),
          SizedBox(width: 44, child: Text(
            '%${a.pct.toStringAsFixed(1).replaceAll('.', ',')}',
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppTokens.textMute, fontSize: 12,
              fontFeatures: [FontFeature.tabularFigures()]),
          )),
          SizedBox(width: 80, child: Text(
            privacy ? Fmt.mask(Fmt.tryStr(a.amount, compact: true)) : Fmt.tryStr(a.amount, compact: true),
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppTokens.text, fontSize: 13,
              fontFeatures: [FontFeature.tabularFigures()]),
          )),
        ]),
      ),
    ]);
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          'Henüz işlem yok',
          style: TextStyle(color: AppTokens.textDim, fontSize: 13),
        ),
      ),
    );
  }
}
