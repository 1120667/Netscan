import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final HistoryService historyService;

  const SettingsScreen({super.key, required this.historyService});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.bg(context),
        elevation: 0,
        title: Text(
          'Ajustes',
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppTheme.text(context),
          ),
        ),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildSectionTitle('APARIENCIA'),
              const SizedBox(height: 12),
              _buildSettingCard(
                context,
                icon: Icons.dark_mode_outlined,
                title: 'Modo Oscuro',
                subtitle: 'Interfaz con fondo oscuro',
                trailing: Switch.adaptive(
                  value: settings.isDarkMode,
                  onChanged: (_) => settings.toggleTheme(),
                  activeColor: AppTheme.primaryCyan,
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('NOTIFICACIONES'),
              const SizedBox(height: 12),
              _buildSettingCard(
                context,
                icon: Icons.notifications_outlined,
                title: 'Notificaciones',
                subtitle: 'Recibe alertas de velocidad',
                trailing: Switch.adaptive(
                  value: settings.notificationsEnabled,
                  onChanged: settings.setNotifications,
                  activeColor: AppTheme.primaryCyan,
                ),
              ),
              _buildSettingCard(
                context,
                icon: Icons.speed_outlined,
                title: 'Prueba automática',
                subtitle: 'Ejecutar prueba al iniciar la app',
                trailing: Switch.adaptive(
                  value: settings.autoTestEnabled,
                  onChanged: settings.setAutoTest,
                  activeColor: AppTheme.primaryCyan,
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('DATOS'),
              const SizedBox(height: 12),
              _buildSettingCard(
                context,
                icon: Icons.delete_outline,
                title: 'Borrar historial',
                subtitle: 'Elimina todas las pruebas guardadas',
                onTap: () => _showClearHistoryDialog(context),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('ACERCA DE'),
              const SizedBox(height: 12),
              _buildSettingCard(
                context,
                icon: Icons.info_outline,
                title: 'Versión',
                subtitle: '1.0.0',
              ),
              _buildSettingCard(
                context,
                icon: Icons.code,
                title: 'NetScan',
                subtitle: 'Speed & Signal Diagnostics',
              ),
              const SizedBox(height: 40),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [AppTheme.primaryCyan, AppTheme.primaryPurple],
                        ),
                      ),
                      child: const Icon(
                        Icons.network_check_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'NetScan',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.text(context),
                      ),
                    ),
                    Text(
                      'Speed & Signal Diagnostics',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: AppTheme.muted(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Builder(
      builder: (context) => Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.2,
          color: AppTheme.muted(context),
        ),
      ),
    );
  }

  Widget _buildSettingCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.muted(context).withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.primaryCyan,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.text(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          color: AppTheme.muted(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) trailing,
                if (onTap != null && trailing == null)
                  Icon(
                    Icons.chevron_right,
                    color: AppTheme.muted(context).withValues(alpha: 0.5),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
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
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancelar',
              style: GoogleFonts.outfit(color: AppTheme.muted(context)),
            ),
          ),
          TextButton(
            onPressed: () async {
              await historyService.clearHistory();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(
              'Borrar',
              style: GoogleFonts.outfit(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}