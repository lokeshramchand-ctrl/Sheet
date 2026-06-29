// ignore_for_file: unnecessary_underscores, curly_braces_in_flow_control_structures, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SheetApp());
}

// ─── DESIGN TOKENS ───────────────────────────────────────────────────────────
class AppColors {
  static const bg        = Color(0xFF09090B);
  static const bgCard    = Color(0xFF141417);
  static const bgHover   = Color(0xFF1E1E22);
  static const border    = Color(0xFF27272A);
  static const borderFoc = Color(0xFF3F3F46);

  static const textMain  = Color(0xFFFAFAFA);
  static const textMuted = Color(0xFFA1A1AA);
  static const textFaint = Color(0xFF52525B);

  static const sApplied      = Color(0xFFA1A1AA);
  static const sInterviewing = Color(0xFF60A5FA);
  static const sOffer        = Color(0xFF34D399);
  static const sRejected     = Color(0xFFF87171);
  static const sGhosted      = Color(0xFFFBBF24);
}

class AppText {
  static const mono = 'monospace';
  static TextStyle label({double size = 13, Color color = AppColors.textMuted, FontWeight weight = FontWeight.w500}) =>
      TextStyle(fontSize: size, color: color, fontWeight: weight, letterSpacing: 0.1);
  static TextStyle value({double size = 32, Color color = AppColors.textMain}) =>
      TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w700, letterSpacing: -1.5, fontFamily: mono);
  static TextStyle title({double size = 15}) =>
      TextStyle(fontSize: size, color: AppColors.textMain, fontWeight: FontWeight.w600, letterSpacing: -0.3);
  static TextStyle body({double size = 13, Color color = AppColors.textMuted}) =>
      TextStyle(fontSize: size, color: color);
}

// ─── DATA MODEL ──────────────────────────────────────────────────────────────
enum AppStatus { applied, interviewing, offer, rejected, ghosted }

extension AppStatusExt on AppStatus {
  String get label {
    switch (this) {
      case AppStatus.applied:      return 'Applied';
      case AppStatus.interviewing: return 'Interviewing';
      case AppStatus.offer:        return 'Offer';
      case AppStatus.rejected:     return 'Rejected';
      case AppStatus.ghosted:      return 'Ghosted';
    }
  }
  Color get color {
    switch (this) {
      case AppStatus.applied:      return AppColors.sApplied;
      case AppStatus.interviewing: return AppColors.sInterviewing;
      case AppStatus.offer:        return AppColors.sOffer;
      case AppStatus.rejected:     return AppColors.sRejected;
      case AppStatus.ghosted:      return AppColors.sGhosted;
    }
  }
}

class JobApplication {
  final DateTime date;
  final String company;
  final String role;
  final AppStatus status;
  const JobApplication({required this.date, required this.company, required this.role, required this.status});
}

// ─── SAMPLE DATA ─────────────────────────────────────────────────────────────
List<JobApplication> _generateData() {
  final rand = math.Random(42);
  final companies = ['Google','Stripe','Figma','Linear','Vercel','OpenAI','Notion','Anthropic','Shopify','Cloudflare','1Password','Datadog','GitHub','Atlassian','MongoDB'];
  final roles = ['Senior Engineer','Product Designer','Staff Eng','Frontend Dev','ML Engineer','Platform Eng','Design Lead'];
  final statuses = [AppStatus.applied, AppStatus.applied, AppStatus.applied, AppStatus.interviewing, AppStatus.rejected, AppStatus.ghosted, AppStatus.offer];
  final now = DateTime.now();
  return List.generate(62, (i) {
    final daysAgo = rand.nextInt(180);
    return JobApplication(
      date: now.subtract(Duration(days: daysAgo)),
      company: companies[rand.nextInt(companies.length)],
      role: roles[rand.nextInt(roles.length)],
      status: statuses[rand.nextInt(statuses.length)],
    );
  })..sort((a, b) => b.date.compareTo(a.date));
}

// ─── ROOT APP ─────────────────────────────────────────────────────────────────
class SheetApp extends StatelessWidget {
  const SheetApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sheet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        fontFamily: 'SF Pro Text',
        colorScheme: const ColorScheme.dark(surface: AppColors.bg),
        scrollbarTheme: ScrollbarThemeData(thumbColor: WidgetStateProperty.all(AppColors.borderFoc)),
      ),
      home: const DashboardScreen(),
    );
  }
}

// ─── DASHBOARD SCREEN ─────────────────────────────────────────────────────────
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  final List<JobApplication> _all = _generateData();
  AppStatus? _filter;
  late AnimationController _kpiController;
  late AnimationController _chartsController;
  late Timer _countdownTimer;
  Duration _remaining = Duration.zero;
  int _selectedNavIndex = 0;

  List<JobApplication> get _filtered =>
      _filter == null ? _all : _all.where((a) => a.status == _filter).toList();

  @override
  void initState() {
    super.initState();
    _kpiController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    _chartsController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();

    final target = DateTime.now().add(const Duration(days: 365));
    _updateCountdown(target);
    _countdownTimer = Timer.periodic(const Duration(minutes: 1), (_) => _updateCountdown(target));
  }

  void _updateCountdown(DateTime target) {
    setState(() { _remaining = target.difference(DateTime.now()); });
  }

  @override
  void dispose() {
    _kpiController.dispose();
    _chartsController.dispose();
    _countdownTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Row(
          children: [
            _Sidebar(selectedIndex: _selectedNavIndex, onSelect: (i) => setState(() => _selectedNavIndex = i)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PageHeader(),
                    const SizedBox(height: 24),
                    _KpiStrip(data: _filtered, animCtrl: _kpiController),
                    const SizedBox(height: 16),
                    _MidRow(data: _all, remaining: _remaining, animCtrl: _chartsController),
                    const SizedBox(height: 16),
                    _BottomRow(data: _all, animCtrl: _chartsController),
                    const SizedBox(height: 16),
                    _AppTable(
                      data: _filtered,
                      activeFilter: _filter,
                      onFilter: (s) => setState(() { _filter = s; _kpiController.forward(from: 0); }),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── SIDEBAR ──────────────────────────────────────────────────────────────────
class _Sidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  const _Sidebar({required this.selectedIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.grid_view_rounded, 'Overview'),
      (Icons.send_outlined, 'Applications'),
      (Icons.bar_chart_rounded, 'Analytics'),
      (Icons.settings_outlined, 'Settings'),
    ];
    return Container(
      width: 64,
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(width: 28, height: 28,
            decoration: BoxDecoration(color: AppColors.textMain, borderRadius: BorderRadius.circular(6)),
            child: const Icon(Icons.bolt_rounded, size: 16, color: AppColors.bg)),
          const SizedBox(height: 32),
          ...items.asMap().entries.map((e) => _SideItem(
            icon: e.value.$1,
            label: e.value.$2,
            selected: selectedIndex == e.key,
            onTap: () => onSelect(e.key),
          )),
          const Spacer(),
          _SideItem(icon: Icons.person_outline_rounded, label: 'Profile', selected: false, onTap: () {}),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SideItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SideItem({required this.icon, required this.label, required this.selected, required this.onTap});
  @override State<_SideItem> createState() => _SideItemState();
}
class _SideItemState extends State<_SideItem> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.label,
      preferBelow: false,
      textStyle: AppText.body(size: 12, color: AppColors.textMain),
      decoration: BoxDecoration(color: AppColors.bgHover, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.border)),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit:  (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 40, height: 40,
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: widget.selected ? AppColors.bgHover : (_hovered ? AppColors.bgHover.withOpacity(0.5) : Colors.transparent),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(widget.icon, size: 18,
              color: widget.selected ? AppColors.textMain : (_hovered ? AppColors.textMuted : AppColors.textFaint)),
          ),
        ),
      ),
    );
  }
}

// ─── PAGE HEADER ──────────────────────────────────────────────────────────────
class _PageHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Overview', style: AppText.title(size: 20)),
          const SizedBox(height: 3),
          Text(_fmtDate(DateTime.now()), style: AppText.body(size: 12, color: AppColors.textFaint)),
        ]),
        const Spacer(),
        _OutlineButton(label: 'Export', icon: Icons.download_outlined, onTap: () {}),
        const SizedBox(width: 8),
        _OutlineButton(label: 'Add Entry', icon: Icons.add, onTap: () {}, filled: true),
      ],
    );
  }
  String _fmtDate(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';
  static const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
}

class _OutlineButton extends StatefulWidget {
  final String label; final IconData icon; final VoidCallback onTap; final bool filled;
  const _OutlineButton({required this.label, required this.icon, required this.onTap, this.filled = false});
  @override State<_OutlineButton> createState() => _OutlineButtonState();
}
class _OutlineButtonState extends State<_OutlineButton> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: widget.filled ? (AppColors.textMain) : (_hovered ? AppColors.bgHover : Colors.transparent),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: widget.filled ? AppColors.textMain : AppColors.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(widget.icon, size: 14, color: widget.filled ? AppColors.bg : AppColors.textMuted),
            const SizedBox(width: 6),
            Text(widget.label, style: AppText.label(size: 12, color: widget.filled ? AppColors.bg : AppColors.textMuted)),
          ]),
        ),
      ),
    );
  }
}

// ─── KPI STRIP ────────────────────────────────────────────────────────────────
class _KpiStrip extends StatelessWidget {
  final List<JobApplication> data;
  final AnimationController animCtrl;
  const _KpiStrip({required this.data, required this.animCtrl});

  @override
  Widget build(BuildContext context) {
    final total = data.length;
    final interviewing = data.where((a) => a.status == AppStatus.interviewing).length;
    final offers = data.where((a) => a.status == AppStatus.offer).length;
    final responded = data.where((a) => a.status != AppStatus.applied).length;
    final rate = total > 0 ? (responded / total * 100) : 0.0;

    return LayoutBuilder(builder: (ctx, constraints) {
      final cols = constraints.maxWidth > 700 ? 4 : 2;
      return GridView.count(
        crossAxisCount: cols, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.8,
        children: [
          _KpiCard(label: 'Total Applications', value: total.toString(), icon: Icons.send_rounded, trend: 'All time submissions', ctrl: animCtrl),
          _KpiCard(label: 'Response Rate',       value: '${rate.toStringAsFixed(1)}%', icon: Icons.show_chart_rounded, trend: 'Responses / Total', ctrl: animCtrl),
          _KpiCard(label: 'Active Pipelines',    value: interviewing.toString(), icon: Icons.rotate_right_rounded, trend: 'Interviews in progress', ctrl: animCtrl),
          _KpiCard(label: 'Offers Secured',      value: offers.toString(), icon: Icons.workspace_premium_rounded, trend: 'Conversion events', ctrl: animCtrl),
        ],
      );
    });
  }
}

class _KpiCard extends StatefulWidget {
  final String label, value, trend; final IconData icon; final AnimationController ctrl;
  const _KpiCard({required this.label, required this.value, required this.trend, required this.icon, required this.ctrl});
  @override State<_KpiCard> createState() => _KpiCardState();
}
class _KpiCardState extends State<_KpiCard> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _hovered ? AppColors.borderFoc : AppColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(widget.label, style: AppText.label()),
            const Spacer(),
            Icon(widget.icon, size: 15, color: AppColors.textFaint),
          ]),
          const SizedBox(height: 10),
          FadeTransition(
            opacity: widget.ctrl,
            child: Text(widget.value, style: AppText.value(size: 28)),
          ),
          const SizedBox(height: 6),
          Text(widget.trend, style: AppText.body(size: 11, color: AppColors.textFaint)),
        ]),
      ),
    );
  }
}

// ─── MID ROW: Heatmap + Countdown ─────────────────────────────────────────────
class _MidRow extends StatelessWidget {
  final List<JobApplication> data;
  final Duration remaining;
  final AnimationController animCtrl;
  const _MidRow({required this.data, required this.remaining, required this.animCtrl});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final wide = constraints.maxWidth > 700;
      if (wide) {
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: _HeatmapCard(data: data, animCtrl: animCtrl)),
          const SizedBox(width: 12),
          Expanded(child: _CountdownCard(remaining: remaining)),
        ]);
      }
      return Column(children: [
        _HeatmapCard(data: data, animCtrl: animCtrl),
        const SizedBox(height: 12),
        _CountdownCard(remaining: remaining),
      ]);
    });
  }
}

class _HeatmapCard extends StatelessWidget {
  final List<JobApplication> data; final AnimationController animCtrl;
  const _HeatmapCard({required this.data, required this.animCtrl});
  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Activity Heatmap', style: AppText.title()),
        const SizedBox(height: 4),
        Text('Submissions over the last 6 months', style: AppText.body(size: 12, color: AppColors.textFaint)),
        const SizedBox(height: 20),
        FadeTransition(
          opacity: animCtrl,
          child: _HeatmapPainter(data: data),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Text('Less', style: AppText.body(size: 10, color: AppColors.textFaint)),
          const SizedBox(width: 6),
          ...List.generate(5, (i) => Container(
            width: 10, height: 10, margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              color: Color.lerp(AppColors.border, const Color(0xFF34D399), i / 4)!,
              borderRadius: BorderRadius.circular(2),
            ),
          )),
          const SizedBox(width: 6),
          Text('More', style: AppText.body(size: 10, color: AppColors.textFaint)),
        ]),
      ]),
    );
  }
}

class _HeatmapPainter extends StatelessWidget {
  final List<JobApplication> data;
  const _HeatmapPainter({required this.data});
  @override
  Widget build(BuildContext context) {
    final countMap = <String, int>{};
    for (final app in data) {
      final k = _key(app.date);
      countMap[k] = (countMap[k] ?? 0) + 1;
    }
    final maxCount = countMap.values.fold(0, math.max);
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - 6, now.day);
    final days = now.difference(start).inDays;

    return SizedBox(
      height: 90,
      child: CustomPaint(
        size: Size.infinite,
        painter: _HeatmapCustomPainter(countMap: countMap, maxCount: maxCount > 0 ? maxCount : 1, days: days, start: start),
      ),
    );
  }
  String _key(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
}

class _HeatmapCustomPainter extends CustomPainter {
  final Map<String, int> countMap; final int maxCount, days; final DateTime start;
  const _HeatmapCustomPainter({required this.countMap, required this.maxCount, required this.days, required this.start});

  String _key(DateTime d) => '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  @override
  void paint(Canvas canvas, Size size) {
    const cellSize = 11.0, gap = 2.5;
    final cellTotal = cellSize + gap;
    final weeks = (days / 7).ceil() + 1;

    for (int w = 0; w < weeks; w++) {
      for (int d = 0; d < 7; d++) {
        final dayOffset = w * 7 + d;
        final date = start.add(Duration(days: dayOffset));
        if (date.isAfter(DateTime.now())) continue;
        final k = _key(date);
        final count = countMap[k] ?? 0;
        final t = count / maxCount;
        final color = count > 0
            ? Color.lerp(const Color(0xFF1E3A2F), const Color(0xFF34D399), t)!
            : AppColors.border;
        final paint = Paint()..color = color;
        final x = w * cellTotal;
        final y = d * cellTotal;
        if (x + cellSize > size.width) continue;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, cellSize, cellSize), const Radius.circular(2)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _CountdownCard extends StatelessWidget {
  final Duration remaining;
  const _CountdownCard({required this.remaining});
  @override
  Widget build(BuildContext context) {
    final days = remaining.inDays;
    return _Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Deadline', style: AppText.title()),
        const SizedBox(height: 4),
        Text('Time remaining until target', style: AppText.body(size: 12, color: AppColors.textFaint)),
        const Spacer(),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: AppColors.bgHover,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: [
              Text(days.toString().padLeft(3, '0'),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 52, fontWeight: FontWeight.w700,
                    color: AppColors.textMain, letterSpacing: -3)),
              const SizedBox(height: 8),
              Text('DAYS REMAINING',
                style: AppText.label(size: 10, color: AppColors.textFaint)),
            ]),
          ),
        ),
        const Spacer(),
      ]),
    );
  }
}

// ─── BOTTOM ROW: Velocity + Companies + Weekly ───────────────────────────────
class _BottomRow extends StatelessWidget {
  final List<JobApplication> data; final AnimationController animCtrl;
  const _BottomRow({required this.data, required this.animCtrl});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final wide = constraints.maxWidth > 700;
      if (wide) {
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _VelocityCard(data: data, animCtrl: animCtrl)),
          const SizedBox(width: 12),
          Expanded(child: _CompaniesCard(data: data, animCtrl: animCtrl)),
          const SizedBox(width: 12),
          Expanded(child: _WeeklyCard(data: data, animCtrl: animCtrl)),
        ]);
      }
      return Column(children: [
        _VelocityCard(data: data, animCtrl: animCtrl),
        const SizedBox(height: 12),
        _CompaniesCard(data: data, animCtrl: animCtrl),
        const SizedBox(height: 12),
        _WeeklyCard(data: data, animCtrl: animCtrl),
      ]);
    });
  }
}

class _VelocityCard extends StatelessWidget {
  final List<JobApplication> data; final AnimationController animCtrl;
  const _VelocityCard({required this.data, required this.animCtrl});
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayMap = <int, int>{};
    for (int i = 0; i < 30; i++) dayMap[i] = 0;
    for (final app in data) {
      final diff = now.difference(app.date).inDays;
      if (diff >= 0 && diff < 30) dayMap[29 - diff] = (dayMap[29 - diff]! + 1);
    }
    final counts = List.generate(30, (i) => dayMap[i]!.toDouble());
    final maxV = counts.fold(0.0, math.max);

    return _Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('30-Day Velocity', style: AppText.title()),
        const SizedBox(height: 4),
        Text('Applications sent per day', style: AppText.body(size: 12, color: AppColors.textFaint)),
        const SizedBox(height: 16),
        SizedBox(
          height: 80,
          child: AnimatedBuilder(
            animation: animCtrl,
            builder: (_, __) => CustomPaint(
              size: Size.infinite,
              painter: _LinePainter(counts: counts, maxV: maxV > 0 ? maxV : 1, progress: animCtrl.value),
            ),
          ),
        ),
      ]),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> counts; final double maxV, progress;
  const _LinePainter({required this.counts, required this.maxV, required this.progress});
  @override
  void paint(Canvas canvas, Size size) {
    if (counts.isEmpty) return;
    final stepX = size.width / (counts.length - 1);
    final points = <Offset>[];
    for (int i = 0; i < counts.length; i++) {
      points.add(Offset(i * stepX, size.height - (counts[i] / maxV) * size.height * 0.85));
    }

    // Area fill
    final areaPath = Path()..moveTo(points.first.dx, size.height);
    for (var p in points) areaPath.lineTo(p.dx, p.dy);
    areaPath..lineTo(points.last.dx, size.height)..close();
    canvas.drawPath(areaPath, Paint()..color = AppColors.bgHover);

    // Line
    final limit = (points.length * progress).round().clamp(1, points.length);
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < limit; i++) linePath.lineTo(points[i].dx, points[i].dy);

    canvas.drawPath(linePath, Paint()
      ..color = AppColors.textMuted
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);

    // Dots for non-zero
    final dotPaint = Paint()..color = AppColors.textMain;
    for (int i = 0; i < limit; i++) {
      if (counts[i] > 0) canvas.drawCircle(points[i], 2.5, dotPaint);
    }

    // Grid lines
    final gridPaint = Paint()..color = AppColors.border..strokeWidth = 1;
    for (int i = 1; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }
  @override bool shouldRepaint(covariant _LinePainter old) => old.progress != progress;
}

class _CompaniesCard extends StatelessWidget {
  final List<JobApplication> data; final AnimationController animCtrl;
  const _CompaniesCard({required this.data, required this.animCtrl});
  @override
  Widget build(BuildContext context) {
    final counts = <String, int>{};
    for (final a in data) counts[a.company] = (counts[a.company] ?? 0) + 1;
    final top = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxV = top.isNotEmpty ? top.first.value : 1;

    return _Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Top Targets', style: AppText.title()),
        const SizedBox(height: 4),
        Text('Most frequent applications', style: AppText.body(size: 12, color: AppColors.textFaint)),
        const SizedBox(height: 16),
        ...top.take(5).map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _BarRow(label: e.key, count: e.value, maxCount: maxV, animCtrl: animCtrl),
        )),
      ]),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label; final int count, maxCount; final AnimationController animCtrl;
  const _BarRow({required this.label, required this.count, required this.maxCount, required this.animCtrl});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      SizedBox(width: 70, child: Text(label, style: AppText.body(size: 11, color: AppColors.textMuted), overflow: TextOverflow.ellipsis)),
      const SizedBox(width: 8),
      Expanded(
        child: AnimatedBuilder(
          animation: animCtrl,
          builder: (_, __) => Stack(alignment: Alignment.centerLeft, children: [
            Container(height: 6, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(3))),
            FractionallySizedBox(
              widthFactor: (count / maxCount) * animCtrl.value,
              child: Container(height: 6, decoration: BoxDecoration(color: AppColors.borderFoc, borderRadius: BorderRadius.circular(3))),
            ),
          ]),
        ),
      ),
      const SizedBox(width: 8),
      Text('$count', style: AppText.label(size: 12, color: AppColors.textMain)),
    ]);
  }
}

class _WeeklyCard extends StatelessWidget {
  final List<JobApplication> data; final AnimationController animCtrl;
  const _WeeklyCard({required this.data, required this.animCtrl});
  @override
  Widget build(BuildContext context) {
    const dayNames = ['S','M','T','W','T','F','S'];
    final counts = List<int>.filled(7, 0);
    for (final a in data) counts[a.date.weekday % 7]++;
    final maxV = counts.fold(0, math.max);

    return _Card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Day-of-Week', style: AppText.title()),
        const SizedBox(height: 4),
        Text('Activity patterns', style: AppText.body(size: 12, color: AppColors.textFaint)),
        const SizedBox(height: 16),
        SizedBox(
          height: 80,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final frac = maxV > 0 ? counts[i] / maxV : 0.0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    AnimatedBuilder(
                      animation: animCtrl,
                      builder: (_, __) => AnimatedContainer(
                        duration: Duration(milliseconds: 400 + i * 50),
                        height: (frac * 54 * animCtrl.value).clamp(3, 54),
                        decoration: BoxDecoration(
                          color: frac > 0 ? AppColors.borderFoc : AppColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(dayNames[i], style: AppText.body(size: 10, color: AppColors.textFaint)),
                  ]),
                ),
              );
            }),
          ),
        ),
      ]),
    );
  }
}

// ─── APPLICATION TABLE ───────────────────────────────────────────────────────
class _AppTable extends StatelessWidget {
  final List<JobApplication> data;
  final AppStatus? activeFilter;
  final ValueChanged<AppStatus?> onFilter;
  const _AppTable({required this.data, required this.activeFilter, required this.onFilter});

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Application Log', style: AppText.title()),
              const SizedBox(height: 3),
              Text('${data.length} records', style: AppText.body(size: 11, color: AppColors.textFaint)),
            ]),
            const Spacer(),
            Wrap(spacing: 6, children: [
              _FilterChip(label: 'All', active: activeFilter == null, onTap: () => onFilter(null)),
              ...AppStatus.values.map((s) => _FilterChip(label: s.label, active: activeFilter == s, onTap: () => onFilter(activeFilter == s ? null : s))),
            ]),
          ]),
        ),
        Container(height: 1, color: AppColors.border),
        // Table header
        _TableHeaderRow(),
        Container(height: 1, color: AppColors.border),
        // Rows
        ...data.take(50).map((app) => _AppRow(app: app)),
      ]),
    );
  }
}

class _FilterChip extends StatefulWidget {
  final String label; final bool active; final VoidCallback onTap;
  const _FilterChip({required this.label, required this.active, required this.onTap});
  @override State<_FilterChip> createState() => _FilterChipState();
}
class _FilterChipState extends State<_FilterChip> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: widget.active ? AppColors.textMain : (_hovered ? AppColors.bgHover : Colors.transparent),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: widget.active ? AppColors.textMain : AppColors.border),
          ),
          child: Text(widget.label,
            style: AppText.label(size: 11, color: widget.active ? AppColors.bg : AppColors.textMuted)),
        ),
      ),
    );
  }
}

class _TableHeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(children: [
        SizedBox(width: 110, child: Text('Date',    style: AppText.label(size: 11, color: AppColors.textFaint))),
        SizedBox(width: 160, child: Text('Company', style: AppText.label(size: 11, color: AppColors.textFaint))),
        Expanded(            child: Text('Role',    style: AppText.label(size: 11, color: AppColors.textFaint))),
        Text('Status', style: AppText.label(size: 11, color: AppColors.textFaint)),
      ]),
    );
  }
}

class _AppRow extends StatefulWidget {
  final JobApplication app;
  const _AppRow({required this.app});
  @override State<_AppRow> createState() => _AppRowState();
}
class _AppRowState extends State<_AppRow> {
  bool _hovered = false;
  static const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  String get _dateStr {
    final d = widget.app.date;
    return '${_months[d.month - 1]} ${d.day}, ${d.year}';
  }
  @override
  Widget build(BuildContext context) {
    final cfg = widget.app.status;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: _hovered ? AppColors.bgHover : Colors.transparent,
        child: Column(children: [
          Container(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(children: [
              SizedBox(width: 110, child: Text(_dateStr, style: AppText.body(size: 12, color: AppColors.textFaint))),
              SizedBox(width: 160, child: Text(widget.app.company, style: AppText.label(size: 13, color: AppColors.textMain), overflow: TextOverflow.ellipsis)),
              Expanded(child: Text(widget.app.role, style: AppText.body(size: 13), overflow: TextOverflow.ellipsis)),
              _StatusBadge(status: cfg),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final AppStatus status;
  const _StatusBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgHover,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: status.color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(status.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: status.color)),
      ]),
    );
  }
}

// ─── CARD WRAPPER ─────────────────────────────────────────────────────────────
class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  const _Card({required this.child, this.padding});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}