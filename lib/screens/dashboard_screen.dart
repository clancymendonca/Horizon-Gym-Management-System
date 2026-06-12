import "dart:async";

import "package:fl_chart/fl_chart.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

import "../models/gym_package.dart";
import "../models/member.dart";
import "../services/api_client.dart";
import "../services/notification_service.dart";
import "landing_screen.dart";
import "login_screen.dart";

const _accent = Color(0xFF2CC295);

bool _isManager(String role) => role == "owner" || role == "admin";

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.apiClient});

  final ApiClient? apiClient;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final ApiClient _apiClient = widget.apiClient ?? ApiClient();
  int _tabIndex = 0;
  bool _initialized = false;
  bool _refreshing = false;
  int _refreshTick = 0;
  String _role = "";
  List<GymPackage> _packages = const [];
  String? _error;
  Map<String, dynamic> _reportSummary = const {};
  List<Map<String, dynamic>> _todayAttendance = const [];
  List<Map<String, dynamic>> _reminderHistory = const [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _refreshing = true;
      _error = null;
    });
    try {
      final valid = await _apiClient.verifySession();
      if (!valid) {
        if (mounted) {
          await _apiClient.logout();
        }
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
          (route) => false,
        );
        return;
      }
      final results = await Future.wait<Object?>([
        _apiClient.getPackages(),
        _apiClient.getReportDashboard(),
        _apiClient.getAttendanceDaily(),
        _apiClient.getReminderHistory(limit: 30, offset: 0),
      ], eagerError: true);
      final packages = results[0]! as List<GymPackage>;
      final report = results[1]! as Map<String, dynamic>;
      final attendance = results[2]! as List<Map<String, dynamic>>;
      final history = results[3]! as List<Map<String, dynamic>>;
      final role = await _apiClient.getCurrentRole() ?? "";
      if (!mounted) return;
      setState(() {
        _packages = packages;
        _reportSummary = report;
        _todayAttendance = attendance;
        _reminderHistory = history;
        _role = role;
        _initialized = true;
        _refreshTick++;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _logout() async {
    await _apiClient.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LandingScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <Widget>[
      MembersTab(
        apiClient: _apiClient,
        packages: _packages,
        role: _role,
        onChanged: _loadData,
      ),
      PackagesTab(
        packages: _packages,
        apiClient: _apiClient,
        role: _role,
        onChanged: _loadData,
      ),
      AnalyticsTab(
        apiClient: _apiClient,
        packagesCount: _packages.length,
        reportSummary: _reportSummary,
        refreshTick: _refreshTick,
      ),
      AttendanceTab(
        apiClient: _apiClient,
        records: _todayAttendance,
        onChanged: _loadData,
      ),
      ReminderTab(
        apiClient: _apiClient,
        history: _reminderHistory,
        onChanged: _loadData,
      ),
      const NotificationsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("Horizon Dashboard (${_role.isEmpty ? "user" : _role})"),
        actions: [
          IconButton(
            onPressed: _refreshing ? null : _loadData,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      // Tabs stay mounted across refreshes and tab switches (IndexedStack),
      // so search text, pagination and chart state are preserved.
      body: !_initialized
          ? Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("Error: $_error", textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _refreshing ? null : _loadData,
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    )
                  : const CircularProgressIndicator(),
            )
          : Column(
              children: [
                if (_refreshing) const LinearProgressIndicator(minHeight: 2),
                if (_error != null)
                  MaterialBanner(
                    content: Text("Refresh failed: $_error"),
                    actions: [
                      TextButton(
                        onPressed: () => setState(() => _error = null),
                        child: const Text("Dismiss"),
                      ),
                    ],
                  ),
                Expanded(child: IndexedStack(index: _tabIndex, children: tabs)),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (value) => setState(() => _tabIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: "Members"),
          NavigationDestination(icon: Icon(Icons.card_membership), label: "Packages"),
          NavigationDestination(icon: Icon(Icons.analytics), label: "Analytics"),
          NavigationDestination(icon: Icon(Icons.fact_check), label: "Attendance"),
          NavigationDestination(icon: Icon(Icons.notifications), label: "Reminder"),
          NavigationDestination(icon: Icon(Icons.notifications_active), label: "Notify"),
        ],
      ),
    );
  }
}

class MembersTab extends StatefulWidget {
  const MembersTab({
    super.key,
    required this.apiClient,
    required this.packages,
    required this.role,
    required this.onChanged,
  });

  final ApiClient apiClient;
  final List<GymPackage> packages;
  final String role;
  final Future<void> Function() onChanged;

  @override
  State<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<MembersTab> {
  final _searchCtrl = TextEditingController();
  final List<Member> _members = [];
  Timer? _searchDebounce;
  int _offset = 0;
  final int _limit = 25;
  int _totalCount = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  bool get _canDelete => _isManager(widget.role);

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) _loadPage(reset: true);
    });
  }

  Future<void> _loadPage({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _offset = 0;
        _hasMore = true;
      });
    } else {
      if (_loadingMore || !_hasMore) return;
      setState(() => _loadingMore = true);
    }
    try {
      final res = await widget.apiClient.getMembersPaged(
        limit: _limit,
        offset: _offset,
        q: _searchCtrl.text,
      );
      if (!mounted) return;
      setState(() {
        if (reset) {
          _members
            ..clear()
            ..addAll(res.members);
        } else {
          _members.addAll(res.members);
        }
        _offset += res.count;
        // Server total respects the search filter, so pagination is exact.
        _totalCount = res.total;
        _hasMore = _members.length < res.total;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load members: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _confirmDelete(Member member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete member"),
        content: Text("Delete ${member.memberName}? This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.apiClient.deleteMember(member.memberId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
      return;
    }
    await _loadPage(reset: true);
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    labelText: "Search members",
                    helperText: _totalCount > 0 ? "$_totalCount members total" : null,
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: _onSearchChanged,
                  onSubmitted: (_) => _loadPage(reset: true),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: widget.packages.isEmpty
                    ? null
                    : () async {
                        await showDialog<void>(
                          context: context,
                          builder: (_) => _AddMemberDialog(
                            apiClient: widget.apiClient,
                            packages: widget.packages,
                          ),
                        );
                        await _loadPage(reset: true);
                        await widget.onChanged();
                      },
                icon: const Icon(Icons.add),
                label: const Text("Add"),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  itemCount: _members.length + 1,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    if (index >= _members.length) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Center(
                          child: _hasMore
                              ? ElevatedButton(
                                  onPressed: _loadingMore ? null : () => _loadPage(reset: false),
                                  child: Text(_loadingMore ? "Loading..." : "Load more"),
                                )
                              : const Text("End of list"),
                        ),
                      );
                    }
                    final m = _members[index];
                    return ListTile(
                      title: Text(m.memberName),
                      subtitle: Text("${m.membershipPackage} • Expiry ${m.packageExpiry ?? "-"}"),
                      onTap: () async {
                        await showDialog<void>(
                          context: context,
                          builder: (_) => _MemberDetailDialog(
                            apiClient: widget.apiClient,
                            memberId: m.memberId,
                          ),
                        );
                        await _loadPage(reset: true);
                      },
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: "Edit",
                            onPressed: () async {
                              await showDialog<void>(
                                context: context,
                                builder: (_) => _EditMemberDialog(
                                  apiClient: widget.apiClient,
                                  member: m,
                                ),
                              );
                              await _loadPage(reset: true);
                              await widget.onChanged();
                            },
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            tooltip: "Renew",
                            onPressed: () async {
                              await showDialog<void>(
                                context: context,
                                builder: (_) => _RenewMemberDialog(
                                  apiClient: widget.apiClient,
                                  member: m,
                                  packages: widget.packages,
                                ),
                              );
                              await _loadPage(reset: true);
                              await widget.onChanged();
                            },
                            icon: const Icon(Icons.autorenew),
                          ),
                          if (_canDelete)
                            IconButton(
                              tooltip: "Delete",
                              onPressed: () => _confirmDelete(m),
                              icon: const Icon(Icons.delete),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class PackagesTab extends StatefulWidget {
  const PackagesTab({
    super.key,
    required this.packages,
    required this.apiClient,
    required this.role,
    required this.onChanged,
  });

  final List<GymPackage> packages;
  final ApiClient apiClient;
  final String role;
  final Future<void> Function() onChanged;

  @override
  State<PackagesTab> createState() => _PackagesTabState();
}

enum _PackageSort { name, priceAsc, priceDesc }

class _PackagesTabState extends State<PackagesTab> {
  final _searchCtrl = TextEditingController();
  _PackageSort _sort = _PackageSort.name;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<GymPackage> get _visiblePackages {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = widget.packages
        .where((p) => query.isEmpty || p.packageName.toLowerCase().contains(query))
        .toList();
    switch (_sort) {
      case _PackageSort.name:
        filtered.sort((a, b) => a.packageName.compareTo(b.packageName));
      case _PackageSort.priceAsc:
        filtered.sort((a, b) => _price(a).compareTo(_price(b)));
      case _PackageSort.priceDesc:
        filtered.sort((a, b) => _price(b).compareTo(_price(a)));
    }
    return filtered;
  }

  static double _price(GymPackage p) => double.tryParse(p.packagePrice) ?? 0;

  Future<void> _confirmDelete(GymPackage p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete package"),
        content: Text("Delete ${p.packageName}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text("Delete")),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.apiClient.deletePackage(p.packageId);
      await widget.onChanged();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = _isManager(widget.role);
    final packages = _visiblePackages;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    labelText: "Search packages",
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<_PackageSort>(
                value: _sort,
                items: const [
                  DropdownMenuItem(value: _PackageSort.name, child: Text("Name")),
                  DropdownMenuItem(value: _PackageSort.priceAsc, child: Text("Price ↑")),
                  DropdownMenuItem(value: _PackageSort.priceDesc, child: Text("Price ↓")),
                ],
                onChanged: (v) => setState(() => _sort = v ?? _PackageSort.name),
              ),
              if (canEdit) ...[
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () async {
                    await showDialog<void>(
                      context: context,
                      builder: (_) => _EditPackageDialog(apiClient: widget.apiClient),
                    );
                    await widget.onChanged();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("New"),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: packages.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, index) {
              final p = packages[index];
              return ListTile(
                title: Text(p.packageName),
                subtitle: Text("${p.packageDuration} • ${p.packagePrice}"),
                trailing: !canEdit
                    ? null
                    : Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: "Edit",
                            onPressed: () async {
                              await showDialog<void>(
                                context: context,
                                builder: (_) => _EditPackageDialog(
                                  apiClient: widget.apiClient,
                                  gymPackage: p,
                                ),
                              );
                              await widget.onChanged();
                            },
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            tooltip: "Delete",
                            onPressed: () => _confirmDelete(p),
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class AnalyticsTab extends StatefulWidget {
  const AnalyticsTab({
    super.key,
    required this.apiClient,
    required this.packagesCount,
    required this.reportSummary,
    required this.refreshTick,
  });

  final ApiClient apiClient;
  final int packagesCount;
  final Map<String, dynamic> reportSummary;

  /// Incremented by the dashboard on each global refresh so charts reload
  /// without remounting the tab.
  final int refreshTick;

  @override
  State<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends State<AnalyticsTab> {
  List<Map<String, dynamic>> _distribution = const [];
  List<Map<String, dynamic>> _revenue = const [];
  int _expiringSoon = 0;
  int _expired = 0;
  bool _loadingCharts = true;
  String? _chartsError;

  static const _palette = [
    _accent,
    Color(0xFF4D96FF),
    Color(0xFFFFB562),
    Color(0xFFFF6B6B),
    Color(0xFFB983FF),
    Color(0xFF6BCB77),
  ];

  @override
  void initState() {
    super.initState();
    _loadCharts();
  }

  @override
  void didUpdateWidget(covariant AnalyticsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) _loadCharts();
  }

  Future<void> _loadCharts() async {
    setState(() {
      _loadingCharts = true;
      _chartsError = null;
    });
    try {
      final distribution = await widget.apiClient.getPackageDistribution();
      final revenue = await widget.apiClient.getRevenueReport();
      final cohorts = await widget.apiClient.getRetentionCohorts(days: 7);
      if (!mounted) return;
      setState(() {
        _distribution = distribution;
        _revenue = revenue;
        _expiringSoon = (cohorts["expiringSoon"] as List<dynamic>? ?? const []).length;
        _expired = (cohorts["expired"] as List<dynamic>? ?? const []).length;
      });
    } catch (e) {
      // Metric tiles still render; show an inline error with retry.
      if (!mounted) return;
      setState(() => _chartsError = e.toString());
    } finally {
      if (mounted) setState(() => _loadingCharts = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Server-side counts: accurate regardless of how many members are
    // loaded client-side.
    final memberCount = (widget.reportSummary["memberCount"] as num?)?.toInt() ?? 0;
    final active = (memberCount - _expired).clamp(0, memberCount);
    final payments = widget.reportSummary["payments"] as Map<String, dynamic>? ?? const {};
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _MetricTile(title: "Members", value: "$memberCount"),
        _MetricTile(title: "Active", value: "$active"),
        _MetricTile(title: "Expired", value: "$_expired"),
        _MetricTile(title: "Expiring in 7 days", value: "$_expiringSoon"),
        _MetricTile(title: "Packages", value: "${widget.packagesCount}"),
        _MetricTile(
          title: "Today Attendance",
          value: "${widget.reportSummary["todayAttendanceCount"] ?? 0}",
        ),
        _MetricTile(title: "Total Collected", value: "${payments["total_collected"] ?? 0}"),
        const SizedBox(height: 16),
        if (_loadingCharts)
          const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
        else if (_chartsError != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text("Failed to load charts: $_chartsError"),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: _loadCharts, child: const Text("Retry")),
                ],
              ),
            ),
          )
        else ...[
          if (_distribution.isNotEmpty) _buildDistributionCard(),
          const SizedBox(height: 16),
          if (_revenue.isNotEmpty) _buildRevenueCard(),
        ],
      ],
    );
  }

  Widget _buildDistributionCard() {
    final total = _distribution.fold<int>(
      0,
      (sum, row) => sum + ((row["count"] as num?)?.toInt() ?? 0),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Members per Package", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 36,
                  sections: [
                    for (var i = 0; i < _distribution.length; i++)
                      PieChartSectionData(
                        value: ((_distribution[i]["count"] as num?)?.toDouble() ?? 0),
                        color: _palette[i % _palette.length],
                        radius: 60,
                        title: total == 0
                            ? ""
                            : "${(((_distribution[i]["count"] as num?)?.toDouble() ?? 0) / total * 100).round()}%",
                        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (var i = 0; i < _distribution.length; i++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _palette[i % _palette.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${_distribution[i]["package"]} (${_distribution[i]["count"]})",
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueCard() {
    final maxTotal = _revenue.fold<double>(
      0,
      (max, row) {
        final value = double.tryParse(row["total"]?.toString() ?? "") ?? 0;
        return value > max ? value : max;
      },
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Monthly Revenue", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: maxTotal == 0 ? 1 : maxTotal * 1.2,
                  barGroups: [
                    for (var i = 0; i < _revenue.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: double.tryParse(_revenue[i]["total"]?.toString() ?? "") ?? 0,
                            color: _accent,
                            width: 18,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ],
                      ),
                  ],
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= _revenue.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _revenue[index]["month"]?.toString() ?? "",
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AttendanceTab extends StatefulWidget {
  const AttendanceTab({
    super.key,
    required this.apiClient,
    required this.records,
    required this.onChanged,
  });

  final ApiClient apiClient;
  final List<Map<String, dynamic>> records;
  final Future<void> Function() onChanged;

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  Member? _selected;
  bool _checkingIn = false;

  Future<void> _checkIn() async {
    final member = _selected;
    if (member == null) return;
    setState(() => _checkingIn = true);
    try {
      await widget.apiClient.attendanceCheckIn(member.memberId);
      if (!mounted) return;
      setState(() => _selected = null);
      await widget.onChanged();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      if (mounted) setState(() => _checkingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Autocomplete<Member>(
                  displayStringForOption: (m) => m.memberName,
                  optionsBuilder: (TextEditingValue value) async {
                    final query = value.text.trim();
                    if (query.length < 2) return const Iterable<Member>.empty();
                    try {
                      final res = await widget.apiClient.getMembersPaged(
                        limit: 10,
                        offset: 0,
                        q: query,
                      );
                      return res.members;
                    } catch (_) {
                      return const Iterable<Member>.empty();
                    }
                  },
                  onSelected: (m) => setState(() => _selected = m),
                  fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        labelText: "Search member to check in",
                        prefixIcon: const Icon(Icons.search),
                        helperText: _selected == null
                            ? "Type at least 2 characters"
                            : "Selected: ${_selected!.memberName}",
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: FilledButton.icon(
                  onPressed: (_selected == null || _checkingIn) ? null : _checkIn,
                  icon: const Icon(Icons.login),
                  label: Text(_checkingIn ? "..." : "Check in"),
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text("Today's records", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: widget.records.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final r = widget.records[i];
              return ListTile(
                title: Text(r["memberName"]?.toString() ?? "Member"),
                subtitle: Text("In: ${r["checkInAt"]} • Out: ${r["checkOutAt"] ?? "-"}"),
                trailing: (r["checkOutAt"] == null && r["id"] is num)
                    ? IconButton(
                        tooltip: "Check out",
                        onPressed: () async {
                          try {
                            await widget.apiClient.attendanceCheckOut((r["id"] as num).toInt());
                            await widget.onChanged();
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text("$e")));
                          }
                        },
                        icon: const Icon(Icons.logout),
                      )
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

class ReminderTab extends StatefulWidget {
  const ReminderTab({
    super.key,
    required this.apiClient,
    required this.history,
    required this.onChanged,
  });

  final ApiClient apiClient;
  final List<Map<String, dynamic>> history;
  final Future<void> Function() onChanged;

  @override
  State<ReminderTab> createState() => _ReminderTabState();
}

class _ReminderTabState extends State<ReminderTab> {
  String _target = "both";
  bool _sending = false;
  bool _alsoNotifyLocally = true;

  Future<void> _notifyLocally() async {
    // Use the server cohorts so local notifications match the selected
    // target instead of a stale client-side member snapshot.
    try {
      final cohorts = await widget.apiClient.getRetentionCohorts(days: 7);
      final targets = <Map<String, dynamic>>[
        if (_target == "expiringSoon" || _target == "both")
          ...(cohorts["expiringSoon"] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>(),
        if (_target == "expired" || _target == "both")
          ...(cohorts["expired"] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>(),
      ];
      for (final member in targets) {
        final memberId = (member["memberId"] as num?)?.toInt();
        if (memberId == null) continue;
        await NotificationService.instance.show(
          id: 5000 + memberId,
          title: "Membership Reminder",
          body: "${member["memberName"] ?? "Member"} — package expires "
              "${member["packageExpiry"] ?? "soon"}.",
        );
      }
    } catch (_) {
      // Local notifications are best-effort; the server already logged
      // the reminders.
    }
  }

  Future<void> _sendBulk() async {
    setState(() => _sending = true);
    try {
      final summary = await widget.apiClient.sendBulkReminders(target: _target, days: 7);
      if (_alsoNotifyLocally) await _notifyLocally();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Reminders: ${summary["sent"] ?? 0} emailed, "
            "${summary["failed"] ?? 0} failed, "
            "${summary["loggedOrSkipped"] ?? 0} logged/skipped "
            "(of ${summary["total"] ?? 0})",
          ),
        ),
      );
      await widget.onChanged();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Email Reminders", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text(
                  "Sends renewal reminder emails from the server to members "
                  "in the selected cohort and logs them in history.",
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: "expiringSoon", label: Text("Expiring soon")),
                    ButtonSegment(value: "expired", label: Text("Expired")),
                    ButtonSegment(value: "both", label: Text("Both")),
                  ],
                  selected: {_target},
                  onSelectionChanged: (s) => setState(() => _target = s.first),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text("Also show local notifications", style: TextStyle(fontSize: 14)),
                  value: _alsoNotifyLocally,
                  onChanged: (v) => setState(() => _alsoNotifyLocally = v),
                ),
                FilledButton.icon(
                  onPressed: _sending ? null : _sendBulk,
                  icon: const Icon(Icons.send),
                  label: Text(_sending ? "Sending..." : "Send reminders"),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text("Reminder History", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...widget.history.map(
          (h) {
            final status = h["deliveryStatus"]?.toString() ?? "logged";
            final isSent = status == "sent";
            final isFailed = status.startsWith("failed");
            return ListTile(
              dense: true,
              leading: Icon(
                isSent
                    ? Icons.mark_email_read
                    : isFailed
                        ? Icons.error_outline
                        : Icons.history,
                color: isSent
                    ? _accent
                    : isFailed
                        ? Colors.redAccent
                        : Colors.white54,
                size: 20,
              ),
              title: Text(
                "${h["memberName"] ?? "Member #${h["memberId"] ?? "-"}"} — ${h["title"] ?? ""}",
              ),
              subtitle: Text("${h["sentAt"]} • $status"),
            );
          },
        ),
      ],
    );
  }
}

class NotificationsTab extends StatefulWidget {
  const NotificationsTab({super.key});

  @override
  State<NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<NotificationsTab> {
  final _title = TextEditingController(text: "Horizon Gym Reminder");
  final _body = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          TextField(controller: _title, decoration: const InputDecoration(labelText: "Title")),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: _body,
              expands: true,
              maxLines: null,
              minLines: null,
              decoration: const InputDecoration(
                labelText: "Message",
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _sending
                  ? null
                  : () async {
                      if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) return;
                      setState(() => _sending = true);
                      try {
                        await NotificationService.instance.show(
                          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
                          title: _title.text.trim(),
                          body: _body.text.trim(),
                        );
                        _body.clear();
                      } finally {
                        if (mounted) setState(() => _sending = false);
                      }
                    },
              icon: const Icon(Icons.notifications),
              label: Text(_sending ? "Sending..." : "Send"),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _MemberDetailDialog extends StatefulWidget {
  const _MemberDetailDialog({
    required this.apiClient,
    required this.memberId,
  });

  final ApiClient apiClient;
  final int memberId;

  @override
  State<_MemberDetailDialog> createState() => _MemberDetailDialogState();
}

class _MemberDetailDialogState extends State<_MemberDetailDialog> {
  Member? _member;
  List<Map<String, dynamic>> _payments = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final member = await widget.apiClient.getMemberById(widget.memberId);
      final payments = await widget.apiClient.getPaymentsByMember(widget.memberId);
      if (!mounted) return;
      setState(() {
        _member = member;
        _payments = payments;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _recordPayment() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => _RecordPaymentDialog(
        apiClient: widget.apiClient,
        memberId: widget.memberId,
      ),
    );
    if (created == true) {
      setState(() => _loading = true);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Member Details"),
      content: SizedBox(
        width: 420,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Text(_error!)
                : ListView(
                    shrinkWrap: true,
                    children: [
                      Text("Name: ${_member?.memberName ?? "-"}"),
                      Text("Phone: ${_member?.memberPhone ?? "-"}"),
                      Text("Email: ${_member?.memberEmail ?? "-"}"),
                      Text("Gender: ${_member?.memberGender ?? "-"}"),
                      Text("Address: ${_member?.memberAddress ?? "-"}"),
                      Text("Package: ${_member?.membershipPackage ?? "-"}"),
                      Text("Expiry: ${_member?.packageExpiry ?? "-"}"),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Payments", style: TextStyle(fontWeight: FontWeight.bold)),
                          TextButton.icon(
                            onPressed: _recordPayment,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text("Record"),
                          ),
                        ],
                      ),
                      if (_payments.isEmpty)
                        const Text("No payments yet", style: TextStyle(color: Colors.white54)),
                      ..._payments.map(
                        (p) => Text("${p["paidAt"]}: ${p["amount"]} (${p["method"]})"),
                      ),
                    ],
                  ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    );
  }
}

class _RecordPaymentDialog extends StatefulWidget {
  const _RecordPaymentDialog({
    required this.apiClient,
    required this.memberId,
  });

  final ApiClient apiClient;
  final int memberId;

  @override
  State<_RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<_RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _method = "cash";
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    setState(() => _saving = true);
    try {
      await widget.apiClient.createPayment(
        memberId: widget.memberId,
        amount: _amountCtrl.text.trim(),
        method: _method,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Record Payment"),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: "Amount"),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return "Amount is required";
                  if (double.tryParse(v.trim()) == null) return "Enter a valid number";
                  return null;
                },
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _method,
                items: const [
                  DropdownMenuItem(value: "cash", child: Text("Cash")),
                  DropdownMenuItem(value: "card", child: Text("Card")),
                  DropdownMenuItem(value: "transfer", child: Text("Bank transfer")),
                ],
                onChanged: (v) => setState(() => _method = v ?? "cash"),
                decoration: const InputDecoration(labelText: "Method"),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(labelText: "Notes (optional)"),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? "Saving..." : "Save")),
      ],
    );
  }
}

class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog({
    required this.apiClient,
    required this.packages,
  });

  final ApiClient apiClient;
  final List<GymPackage> packages;

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String? _package;
  String? _gender;
  DateTime? _dateOfBirth;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.packages.isNotEmpty) _package = widget.packages.first.packageName;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _package == null) return;
    setState(() => _saving = true);
    try {
      await widget.apiClient.createMember(
        CreateMemberPayload(
          memberName: _nameCtrl.text.trim(),
          joinDate: DateFormat("yyyy-MM-dd").format(DateTime.now()),
          membershipPackage: _package!,
          memberPhone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
          memberEmail: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
          memberAddress: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
          memberGender: _gender,
          dateOfBirth: _dateOfBirth == null
              ? null
              : DateFormat("yyyy-MM-dd").format(_dateOfBirth!),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Member"),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: "Name"),
                  validator: (v) => (v == null || v.trim().isEmpty) ? "Name is required" : null,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _package,
                  items: widget.packages
                      .map((p) => DropdownMenuItem(value: p.packageName, child: Text(p.packageName)))
                      .toList(),
                  onChanged: (v) => setState(() => _package = v),
                  decoration: const InputDecoration(labelText: "Package"),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  items: const [
                    DropdownMenuItem(value: "Male", child: Text("Male")),
                    DropdownMenuItem(value: "Female", child: Text("Female")),
                    DropdownMenuItem(value: "Other", child: Text("Other")),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                  decoration: const InputDecoration(labelText: "Gender (optional)"),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dateOfBirth == null
                            ? "Date of birth: not set"
                            : "Date of birth: ${DateFormat("yyyy-MM-dd").format(_dateOfBirth!)}",
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          firstDate: DateTime(1920),
                          lastDate: DateTime.now(),
                          initialDate: _dateOfBirth ?? DateTime(2000),
                        );
                        if (picked != null) setState(() => _dateOfBirth = picked);
                      },
                      child: const Text("Pick"),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: "Phone")),
                const SizedBox(height: 8),
                TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: "Email")),
                const SizedBox(height: 8),
                TextFormField(controller: _addressCtrl, decoration: const InputDecoration(labelText: "Address")),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text("Cancel")),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? "Saving..." : "Save")),
      ],
    );
  }
}

class _EditMemberDialog extends StatefulWidget {
  const _EditMemberDialog({
    required this.apiClient,
    required this.member,
  });

  final ApiClient apiClient;
  final Member member;

  @override
  State<_EditMemberDialog> createState() => _EditMemberDialogState();
}

class _EditMemberDialogState extends State<_EditMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  String? _gender;
  DateTime? _dateOfBirth;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.member.memberName);
    _phoneCtrl = TextEditingController(text: widget.member.memberPhone ?? "");
    _emailCtrl = TextEditingController(text: widget.member.memberEmail ?? "");
    _addressCtrl = TextEditingController(text: widget.member.memberAddress ?? "");
    final gender = widget.member.memberGender;
    if (gender != null && {"Male", "Female", "Other"}.contains(gender)) {
      _gender = gender;
    }
    _dateOfBirth = DateTime.tryParse(widget.member.dateOfBirth ?? "");
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    setState(() => _saving = true);
    try {
      await widget.apiClient.updateMember(
        memberId: widget.member.memberId,
        updates: {
          "memberName": _nameCtrl.text.trim(),
          "memberPhone": _phoneCtrl.text.trim(),
          "memberEmail": _emailCtrl.text.trim(),
          "memberAddress": _addressCtrl.text.trim(),
          if (_gender != null) "memberGender": _gender,
          if (_dateOfBirth != null)
            "dateOfBirth": DateFormat("yyyy-MM-dd").format(_dateOfBirth!),
        },
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Edit Member"),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: "Name"),
                  validator: (v) => (v == null || v.trim().isEmpty) ? "Name is required" : null,
                ),
                const SizedBox(height: 8),
                TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: "Phone")),
                const SizedBox(height: 8),
                TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: "Email")),
                const SizedBox(height: 8),
                TextFormField(controller: _addressCtrl, decoration: const InputDecoration(labelText: "Address")),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  items: const [
                    DropdownMenuItem(value: "Male", child: Text("Male")),
                    DropdownMenuItem(value: "Female", child: Text("Female")),
                    DropdownMenuItem(value: "Other", child: Text("Other")),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                  decoration: const InputDecoration(labelText: "Gender"),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dateOfBirth == null
                            ? "Date of birth: not set"
                            : "Date of birth: ${DateFormat("yyyy-MM-dd").format(_dateOfBirth!)}",
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          firstDate: DateTime(1920),
                          lastDate: DateTime.now(),
                          initialDate: _dateOfBirth ?? DateTime(2000),
                        );
                        if (picked != null) setState(() => _dateOfBirth = picked);
                      },
                      child: const Text("Pick"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text("Cancel")),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? "Saving..." : "Save")),
      ],
    );
  }
}

class _RenewMemberDialog extends StatefulWidget {
  const _RenewMemberDialog({
    required this.apiClient,
    required this.member,
    required this.packages,
  });

  final ApiClient apiClient;
  final Member member;
  final List<GymPackage> packages;

  @override
  State<_RenewMemberDialog> createState() => _RenewMemberDialogState();
}

class _RenewMemberDialogState extends State<_RenewMemberDialog> {
  late final TextEditingController _nameCtrl;
  final _paymentCtrl = TextEditingController();
  DateTime _renewalDate = DateTime.now();
  String? _package;
  String _paymentMethod = "cash";
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.member.memberName);
    _package = widget.member.membershipPackage;
    final match = widget.packages.where((p) => p.packageName == _package);
    if (match.isNotEmpty) _paymentCtrl.text = match.first.packagePrice;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _paymentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_package == null || _package!.isEmpty) return;
    setState(() => _saving = true);
    try {
      await widget.apiClient.renewMember(
        memberId: widget.member.memberId,
        memberName: _nameCtrl.text.trim(),
        membershipPackage: _package!,
        renewalDate: DateFormat("yyyy-MM-dd").format(_renewalDate),
        paymentAmount: _paymentCtrl.text.trim().isEmpty ? null : _paymentCtrl.text.trim(),
        paymentMethod: _paymentMethod,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Renew Member"),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: "Name")),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _package,
                items: widget.packages
                    .map((p) => DropdownMenuItem(value: p.packageName, child: Text(p.packageName)))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _package = v;
                    final match = widget.packages.where((p) => p.packageName == v);
                    if (match.isNotEmpty) _paymentCtrl.text = match.first.packagePrice;
                  });
                },
                decoration: const InputDecoration(labelText: "Package"),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text("Renewal date: ${DateFormat("yyyy-MM-dd").format(_renewalDate)}"),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                        initialDate: _renewalDate,
                      );
                      if (picked != null) setState(() => _renewalDate = picked);
                    },
                    child: const Text("Pick date"),
                  ),
                ],
              ),
              const Divider(),
              TextField(
                controller: _paymentCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: "Payment amount (leave empty to skip)",
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _paymentMethod,
                items: const [
                  DropdownMenuItem(value: "cash", child: Text("Cash")),
                  DropdownMenuItem(value: "card", child: Text("Card")),
                  DropdownMenuItem(value: "transfer", child: Text("Bank transfer")),
                ],
                onChanged: (v) => setState(() => _paymentMethod = v ?? "cash"),
                decoration: const InputDecoration(labelText: "Payment method"),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text("Cancel")),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? "Saving..." : "Save")),
      ],
    );
  }
}

class _EditPackageDialog extends StatefulWidget {
  const _EditPackageDialog({required this.apiClient, this.gymPackage});

  final ApiClient apiClient;

  /// When null the dialog creates a new package.
  final GymPackage? gymPackage;

  @override
  State<_EditPackageDialog> createState() => _EditPackageDialogState();
}

class _EditPackageDialogState extends State<_EditPackageDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _priceCtrl;
  bool _saving = false;

  static final _durationPattern = RegExp(r"^\s*\d+\s*MONTHS?\s*$", caseSensitive: false);

  bool get _isNew => widget.gymPackage == null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.gymPackage?.packageName ?? "");
    _durationCtrl = TextEditingController(text: widget.gymPackage?.packageDuration ?? "1 MONTH");
    _priceCtrl = TextEditingController(text: widget.gymPackage?.packagePrice ?? "");
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _durationCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    setState(() => _saving = true);
    try {
      if (_isNew) {
        await widget.apiClient.createPackage(
          packageName: _nameCtrl.text.trim(),
          packagePrice: _priceCtrl.text.trim(),
          packageDuration: _durationCtrl.text.trim(),
        );
      } else {
        await widget.apiClient.updatePackage(
          packageId: widget.gymPackage!.packageId,
          packageName: _nameCtrl.text.trim(),
          packagePrice: _priceCtrl.text.trim(),
          packageDuration: _durationCtrl.text.trim(),
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isNew ? "New Package" : "Edit Package"),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: "Name"),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? "Name is required" : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _durationCtrl,
                decoration: const InputDecoration(
                  labelText: "Duration",
                  helperText: "e.g. 1 MONTH or 3 MONTHS",
                ),
                validator: (v) => (v == null || !_durationPattern.hasMatch(v))
                    ? 'Use a format like "1 MONTH" or "3 MONTHS"'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: "Price"),
                validator: (v) {
                  final price = double.tryParse(v?.trim() ?? "");
                  if (price == null || price < 0) return "Enter a valid price";
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text("Cancel")),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? "Saving..." : "Save")),
      ],
    );
  }
}
