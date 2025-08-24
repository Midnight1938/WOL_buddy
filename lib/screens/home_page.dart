import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:wolbuddy/providers/network_status_provider.dart';
import 'package:wolbuddy/widgets/status_card.dart';
import 'package:wolbuddy/widgets/activity_list.dart';
import 'package:wolbuddy/screens/settings_page.dart';
import 'package:wolbuddy/platform_widgets.dart';

// Safe platform detection that works on all platforms
bool get _isIOS => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NetworkStatusProvider>(context, listen: false).initialize();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh status when app comes to foreground
      Provider.of<NetworkStatusProvider>(context, listen: false)
          .refreshStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return platformScaffold(
      title: 'wolbuddy',
      actions: [
        _isIOS
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
                  );
                },
                child: const Icon(CupertinoIcons.settings),
              )
            : IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.settings),
                tooltip: 'Settings',
              ),
      ],
      body: Consumer<NetworkStatusProvider>(
        builder: (context, provider, child) {
          Widget content = SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                StatusCard(
                  status: provider.currentStatus,
                  isMonitoring: provider.isMonitoring,
                  targetSsid: provider.targetSsid,
                  onRefresh: provider.refreshStatus,
                ),

                if (!provider.isConfigured)
                  _buildConfigurationPrompt(context)
                else
                  _buildControlPanel(context, provider),

                ActivityList(
                  activities: provider.activityLogs,
                  onClear: () => _showClearConfirmation(context, provider),
                ),

                const SizedBox(height: 80), // Space for FAB
              ],
            ),
          );

          if (_isIOS) {
            return CupertinoScrollbar(
              child: CustomScrollView(
                slivers: [
                  CupertinoSliverRefreshControl(
                    onRefresh: provider.refreshStatus,
                  ),
                  SliverToBoxAdapter(child: content),
                ],
              ),
            );
          } else {
            return RefreshIndicator(
              onRefresh: provider.refreshStatus,
              child: content,
            );
          }
        },
      ),
      floatingActionButton: Consumer<NetworkStatusProvider>(
        builder: (context, provider, child) {
          if (!provider.isConfigured) return const SizedBox.shrink();

          if (_isIOS) {
            return CupertinoButton(
              onPressed: provider.isMonitoring
                  ? provider.stopMonitoring
                  : provider.startMonitoring,
              color: provider.isMonitoring
                  ? CupertinoColors.destructiveRed
                  : CupertinoColors.activeBlue,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              borderRadius: BorderRadius.circular(25),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    provider.isMonitoring
                        ? CupertinoIcons.stop_fill
                        : CupertinoIcons.play_fill,
                    color: CupertinoColors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    provider.isMonitoring ? 'Stop' : 'Start',
                    style: const TextStyle(
                      color: CupertinoColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          } else {
            return FloatingActionButton.extended(
              onPressed: provider.isMonitoring
                  ? provider.stopMonitoring
                  : provider.startMonitoring,
              icon: Icon(
                provider.isMonitoring ? Icons.stop : Icons.play_arrow,
                color: Colors.white,
              ),
              label: Text(
                provider.isMonitoring ? 'Stop' : 'Start',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              backgroundColor: provider.isMonitoring
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.primary,
            );
          }
        },
      ),
    );
  }

  Widget _buildConfigurationPrompt(BuildContext context) {
    final provider = Provider.of<NetworkStatusProvider>(context, listen: false);
    final theme = Theme.of(context);
    final device = provider.wolDevice;
    if (provider.isConfigured && device != null && device.isValid) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.devices_other,
              size: 48,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            device.name,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            device.macAddress,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            device.ipAddress,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.settings_outlined,
            size: 48,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Setup Required',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Configure your target WiFi network and Wake-on-LAN device to get started.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 20),
        platformButton(
          text: 'Open Settings',
          onPressed: () {
            Navigator.of(context).push(
              _isIOS
                  ? CupertinoPageRoute(
                      builder: (context) => const SettingsPage(),
                    )
                  : MaterialPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildControlPanel(
      BuildContext context, NetworkStatusProvider provider) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                  Icon(
                    Icons.tune,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Quick Actions',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: provider.wolDevice?.isValid == true
                          ? provider.sendManualWol
                          : null,
                      icon: const Icon(Icons.send),
                      label: const Text('Send WOL'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SettingsPage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.settings),
                      label: const Text('Settings'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuration',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Target: ${provider.targetSsid ?? 'Not set'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                    Text(
                      'Device: ${provider.wolDevice?.name ?? 'Not configured'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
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

  void _showClearConfirmation(
      BuildContext context, NetworkStatusProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange),
            SizedBox(width: 8),
            Text('Clear Activity'),
          ],
        ),
        content: const Text(
          'Are you sure you want to clear all activity logs? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              provider.clearActivityLogs();
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
