import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/speed_test_record.dart';
import '../providers/settings_provider.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  final HistoryService historyService;

  const HistoryScreen({super.key, required this.historyService});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late List<SpeedTestRecord> _history;
  late Map<String, dynamic> _stats;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _history = widget.historyService.getHistory();
      _stats = widget.historyService.getStatistics();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);

    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.bg(context),
        elevation: 0,
        title: Text(
          'Historial',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.text(context),
          ),
        ),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: Icon(Icons.delete_outline, color: AppTheme.muted(context)),
              onPressed: _confirmClear,
            ),
        ],
      ),
      body: _history.isEmpty ? _buildEmptyState() : _buildContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: AppTheme.muted(context).withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Sin pruebas guardadas',
            style: GoogleFonts.outfit(
              fontSize: 18,
              color: AppTheme.muted(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Realiza una prueba para ver el historial',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: AppTheme.muted(context).withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildStatsCard()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Text(
              'PRUEBAS RECIENTES',
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.2,
                color: AppTheme.muted(context),
              ),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildHistoryItem(_history[index]),
            childCount: _history.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildStatsCard() {
    final isDark = AppTheme.isDark(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryCyan.withValues(alpha: isDark ? 0.15 : 0.1),
              AppTheme.primaryPurple.withValues(alpha: isDark ? 0.15 : 0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: AppTheme.muted(context).withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ESTADÍSTICAS',
              style: GoogleFonts.outfit(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.2,
                color: AppTheme.muted(context),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Prom. Download',
                    '${(_stats['avgDownload'] as double).toStringAsFixed(1)} Mbps',
                    AppTheme.primaryCyan,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Prom. Upload',
                    '${(_stats['avgUpload'] as double).toStringAsFixed(1)} Mbps',
                    AppTheme.primaryPurple,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Prom. Ping',
                    '${(_stats['avgPing'] as double).toStringAsFixed(0)} ms',
                    AppTheme.accentGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Mejor Download',
                    '${(_stats['bestDownload'] as double).toStringAsFixed(1)} Mbps',
                    AppTheme.accentGreen,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Mejor Upload',
                    '${(_stats['bestUpload'] as double).toStringAsFixed(1)} Mbps',
                    AppTheme.accentGreen,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Total pruebas',
                    '${_stats['totalTests']}',
                    AppTheme.accentYellow,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 10,
            color: AppTheme.muted(context),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(SpeedTestRecord record) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('HH:mm');
    final isDark = AppTheme.isDark(context);

    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.withValues(alpha: 0.2),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      onDismissed: (_) async {
        await widget.historyService.deleteRecord(record.id);
        _loadData();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppTheme.card(context),
            border: Border.all(
              color: AppTheme.muted(context).withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryCyan.withValues(alpha: 0.2),
                      AppTheme.primaryPurple.withValues(alpha: 0.2),
                    ],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dateFormat.format(record.timestamp).split(' ')[0],
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.text(context).withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      dateFormat.format(record.timestamp).split(' ')[1],
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.text(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.arrow_downward,
                          size: 14,
                          color: AppTheme.primaryCyan,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${record.downloadMbps.toStringAsFixed(1)} Mbps',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryCyan,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.arrow_upward,
                          size: 14,
                          color: AppTheme.primaryPurple,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${record.uploadMbps.toStringAsFixed(1)} Mbps',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryPurple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 12,
                          color: AppTheme.muted(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${record.pingMs} ms',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: AppTheme.muted(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.access_time,
                          size: 12,
                          color: AppTheme.muted(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          timeFormat.format(record.timestamp),
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: AppTheme.muted(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmClear() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.card(context),
        title: Text(
          '¿Borrar historial?',
          style: GoogleFonts.outfit(color: AppTheme.text(context)),
        ),
        content: Text(
          'Esta acción no se puede deshacer.',
          style: GoogleFonts.outfit(color: AppTheme.muted(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancelar',
              style: GoogleFonts.outfit(color: AppTheme.muted(context)),
            ),
          ),
          TextButton(
            onPressed: () async {
              await widget.historyService.clearHistory();
              if (mounted) {
                Navigator.pop(context);
                _loadData();
              }
            },
            child: Text('Borrar', style: GoogleFonts.outfit(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
