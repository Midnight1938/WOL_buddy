import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:wolbuddy/providers/network_status_provider.dart';
import 'package:wolbuddy/widgets/device_config_card.dart';
import 'package:wolbuddy/widgets/wifi_network_picker.dart';
import 'package:wolbuddy/models/wol_device.dart';
import 'package:wolbuddy/platform_widgets.dart';
import 'package:file_saver/file_saver.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? _selectedNetwork;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<NetworkStatusProvider>(context, listen: false);
      setState(() {
        _selectedNetwork = provider.targetSsid;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMaterial = Theme.of(context).platform == TargetPlatform.android ||
        Theme.of(context).platform == TargetPlatform.fuchsia ||
        Theme.of(context).platform == TargetPlatform.linux ||
        Theme.of(context).platform == TargetPlatform.windows ||
        Theme.of(context).platform == TargetPlatform.macOS;
    return isMaterial
        ? Scaffold(
            appBar: AppBar(
              title: const Text('Settings'),
              centerTitle: false,
            ),
            body: Consumer<NetworkStatusProvider>(
              builder: (context, provider, child) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildWifiConfigCard(context, provider),
                      DeviceConfigCard(
                        device: provider.wolDevice,
                        onSave: (device) => provider.setWolDevice(device),
                        onTestWol: provider.wolDevice?.isValid == true
                            ? provider.sendManualWol
                            : null,
                      ),
                      _buildPingIntervalSection(context, provider),
                      _buildImportExportButtons(context),
                      _buildInfoCard(context),
                      // --- Battery Optimization Exemption Button ---
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16.0, horizontal: 24.0),
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.battery_alert),
                          label: const Text(
                              'Allow Unrestricted Background Activity'),
                          onPressed: () async {
                            final provider =
                                Provider.of<NetworkStatusProvider>(context,
                                    listen: false);
                            await provider.requestBatteryOptimizationExemption(context);
                          },
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                );
              },
            ),
          )
        : CupertinoPageScaffold(
            navigationBar: const CupertinoNavigationBar(
              middle: Text('Settings'),
            ),
            child: Consumer<NetworkStatusProvider>(
              builder: (context, provider, child) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildWifiConfigCard(context, provider),
                      DeviceConfigCard(
                        device: provider.wolDevice,
                        onSave: (device) => provider.setWolDevice(device),
                        onTestWol: provider.wolDevice?.isValid == true
                            ? provider.sendManualWol
                            : null,
                      ),
                      _buildPingIntervalSection(context, provider),
                      _buildImportExportButtons(context),
                      _buildInfoCard(context),
                      // --- Battery Optimization Exemption Button ---
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16.0, horizontal: 24.0),
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.battery_alert),
                          label: const Text(
                              'Allow Unrestricted Background Activity'),
                          onPressed: () async {
                            final provider =
                                Provider.of<NetworkStatusProvider>(context,
                                    listen: false);
                            await provider.requestBatteryOptimizationExemption(context);
                          },
                        ),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                );
              },
            ),
          );
  }

  Widget _buildWifiConfigCard(
      BuildContext context, NetworkStatusProvider provider) {
    final theme = Theme.of(context);

    return platformCard(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.wifi,
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Target WiFi Network',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'The network to monitor for reconnection',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            WiFiNetworkPicker(
              initialValue: provider.targetSsid,
              onNetworkSelected: (network) {
                setState(() {
                  _selectedNetwork = network;
                });
              },
            ),
            if (provider.currentStatus.ssid != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Currently connected to: ${provider.currentStatus.ssid}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: platformButton(
                    text: 'Clear',
                    isPrimary: false,
                    onPressed: () {
                      setState(() {
                        _selectedNetwork = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: platformButton(
                    text: 'Save Network',
                    onPressed: _selectedNetwork != null
                        ? () => _saveWifiConfig(provider)
                        : () {},
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // In _buildPingIntervalSection, add a switch before the slider
  Widget _buildPingIntervalSection(
      BuildContext context, NetworkStatusProvider provider) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              const Text('Enable Device Pinging:'),
              const Spacer(),
              Switch(
                value: provider.pingEnabled,
                onChanged: (value) {
                  provider.setPingEnabled(value);
                },
              ),
            ],
          ),
        ),
        if (provider.pingEnabled) // Only show interval settings if pinging is enabled
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                const Text('Ping Interval:'),
                const SizedBox(width: 12),
                Expanded(
                  child: Slider(
                    value: provider.pingInterval.toDouble(),
                    min: 2,
                    max: 1400,
                    divisions: 280,
                    label: '${provider.pingInterval}m',
                    onChanged: (value) {
                      provider.setPingInterval(value.round());
                    },
                  ),
                ),
                SizedBox(
                  width: 48,
                  child:
                      Text('${provider.pingInterval}m', textAlign: TextAlign.right),
                ),
              ],
            ),
          ),
      ],
    );
  }


  Widget _buildInfoCard(BuildContext context) {
    final theme = Theme.of(context);

    return platformCard(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'How It Works',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoStep(
              context,
              '1',
              'Monitor Network',
              'wolbuddy continuously monitors your connection to the specified WiFi network.',
            ),
            _buildInfoStep(
              context,
              '2',
              'Detect Reconnection',
              'When the app detects you\'ve reconnected to the target network after a disconnection, it triggers the next step.',
            ),
            _buildInfoStep(
              context,
              '3',
              'Send Wake-on-LAN',
              'A magic packet is sent to your configured device, waking it up from sleep or standby mode.',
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
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tip: Make sure Wake-on-LAN is enabled in your target device\'s BIOS/network settings.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoStep(
      BuildContext context, String number, String title, String description) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                number,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveWifiConfig(NetworkStatusProvider provider) {
    if (_selectedNetwork != null) {
      provider.setTargetSsid(_selectedNetwork!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text('Target network "$_selectedNetwork" saved successfully'),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  Widget _buildImportExportButtons(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.file_upload),
                  label: const Text('Import Settings'),
                  onPressed: () async {
                    final controller = TextEditingController();
                    final result = await showDialog<String>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Import Settings'),
                        content: TextField(
                          controller: controller,
                          decoration: const InputDecoration(
                              hintText: 'Paste settings JSON here'),
                          minLines: 2,
                          maxLines: 8,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context)
                                .pop(controller.text.trim()),
                            child: const Text('Import'),
                          ),
                        ],
                      ),
                    );
                    if (result != null && result.isNotEmpty) {
                      try {
                        final map = Map<String, dynamic>.from(
                            await Future.value(jsonDecode(result)));
                        if (map.containsKey('ssid')) {
                          await Provider.of<NetworkStatusProvider>(context,
                                  listen: false)
                              .setTargetSsid(map['ssid']);
                        }
                        if (map.containsKey('wolDevice')) {
                          await Provider.of<NetworkStatusProvider>(context,
                                  listen: false)
                              .setWolDevice(
                                  WolDevice.fromJson(map['wolDevice']));
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text('Settings imported successfully')));
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Invalid settings JSON')));
                        }
                      }
                    }
                  },
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.file_download),
                  label: const Text('Export Settings'),
                  onPressed: () async {
                    final provider = Provider.of<NetworkStatusProvider>(context,
                        listen: false);
                    final exportMap = {
                      'ssid': provider.targetSsid,
                      'wolDevice': provider.wolDevice?.toJson(),
                      'pingInterval': provider.pingInterval,
                    };
                    final jsonStr =
                        const JsonEncoder.withIndent('  ').convert(exportMap);
                    final fileName =
                        'wolbuddy_settings_${DateTime.now().millisecondsSinceEpoch}.json';
                    final bytes = Uint8List.fromList(jsonStr
                        .codeUnits); // Fix: convert List<int> to Uint8List
                    await FileSaver.instance.saveFile(
                      name: fileName,
                      bytes: bytes,
                      ext: 'json',
                      mimeType: MimeType.json,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Settings exported!')),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
