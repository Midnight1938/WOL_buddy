import 'package:flutter/material.dart';
import 'package:wolbuddy/models/wifi_status.dart';
import 'package:wolbuddy/theme.dart';
import 'package:wolbuddy/platform_widgets.dart';

class StatusCard extends StatelessWidget {
  final WifiStatus status;
  final bool isMonitoring;
  final String? targetSsid;
  final VoidCallback? onRefresh;

  const StatusCard({
    super.key,
    required this.status,
    required this.isMonitoring,
    this.targetSsid,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return platformCard(
      margin: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildStatusIcon(theme, isDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getStatusTitle(),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(theme, isDark),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getStatusSubtitle(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onRefresh != null)
                    IconButton(
                      onPressed: onRefresh,
                      icon: Icon(
                        Icons.refresh,
                        color: theme.colorScheme.primary,
                      ),
                      tooltip: 'Refresh',
                    ),
                ],
              ),
              if (status.ssid != null || status.ipAddress != null) ...[
                const SizedBox(height: 16),
                _buildInfoRow(
                  context,
                  Icons.wifi,
                  'Network',
                  status.ssid ?? 'Unknown',
                ),
                if (status.ipAddress != null)
                  _buildInfoRow(
                    context,
                    Icons.location_on,
                    'IP Address',
                    status.ipAddress!,
                  ),
              ],
              if (isMonitoring && targetSsid != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.radar,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Monitoring "$targetSsid"',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Last updated: ${_formatTime(status.timestamp)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(ThemeData theme, bool isDark) {
    IconData iconData;
    Color iconColor;

    switch (status.status) {
      case ConnectionStatus.connected:
        iconData = Icons.wifi;
        iconColor =
            isDark ? DarkModeColors.darkSuccess : LightModeColors.lightSuccess;
        break;
      case ConnectionStatus.reconnected:
        iconData = Icons.wifi_tethering;
        iconColor = theme.colorScheme.primary;
        break;
      case ConnectionStatus.monitoring:
        iconData = Icons.radar;
        iconColor =
            isDark ? DarkModeColors.darkWarning : LightModeColors.lightWarning;
        break;
      case ConnectionStatus.disconnected:
      default:
        iconData = Icons.wifi_off;
        iconColor = isDark
            ? DarkModeColors.darkDisconnected
            : LightModeColors.lightDisconnected;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconData,
        color: iconColor,
        size: 28,
      ),
    );
  }

  Color _getStatusColor(ThemeData theme, bool isDark) {
    switch (status.status) {
      case ConnectionStatus.connected:
        return isDark
            ? DarkModeColors.darkSuccess
            : LightModeColors.lightSuccess;
      case ConnectionStatus.reconnected:
        return theme.colorScheme.primary;
      case ConnectionStatus.monitoring:
        return isDark
            ? DarkModeColors.darkWarning
            : LightModeColors.lightWarning;
      case ConnectionStatus.disconnected:
      default:
        return isDark
            ? DarkModeColors.darkDisconnected
            : LightModeColors.lightDisconnected;
    }
  }

  String _getStatusTitle() {
    switch (status.status) {
      case ConnectionStatus.connected:
        return 'Connected';
      case ConnectionStatus.reconnected:
        return 'Reconnected!';
      case ConnectionStatus.monitoring:
        return 'Monitoring';
      case ConnectionStatus.disconnected:
      default:
        return 'Disconnected';
    }
  }

  String _getStatusSubtitle() {
    switch (status.status) {
      case ConnectionStatus.connected:
        return 'WiFi connection is active';
      case ConnectionStatus.reconnected:
        return 'Wake-on-LAN command sent';
      case ConnectionStatus.monitoring:
        return 'Watching for network changes';
      case ConnectionStatus.disconnected:
      default:
        return 'No WiFi connection detected';
    }
  }

  Widget _buildInfoRow(
      BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${dateTime.day}/${dateTime.month} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}
