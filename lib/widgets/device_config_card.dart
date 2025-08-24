import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wolbuddy/models/wol_device.dart';
import 'package:wolbuddy/services/wake_on_lan_service.dart';
import 'package:wolbuddy/platform_widgets.dart';

// Safe platform detection that works on all platforms
bool get _isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

class DeviceConfigCard extends StatefulWidget {
  final WolDevice? device;
  final Function(WolDevice) onSave;
  final VoidCallback? onTestWol;

  const DeviceConfigCard({
    super.key,
    this.device,
    required this.onSave,
    this.onTestWol,
  });

  @override
  State<DeviceConfigCard> createState() => _DeviceConfigCardState();
}

class _DeviceConfigCardState extends State<DeviceConfigCard> {
  late TextEditingController _nameController;
  late TextEditingController _macController;
  late TextEditingController _ipController;
  late TextEditingController _portController;
  late TextEditingController _pingPortController;

  final _formKey = GlobalKey<FormState>();
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.device?.name ?? '');
    _macController =
        TextEditingController(text: widget.device?.macAddress ?? '');
    _ipController = TextEditingController(text: widget.device?.ipAddress ?? '');
    _portController =
        TextEditingController(text: widget.device?.port.toString() ?? '9');
    _pingPortController =
        TextEditingController(text: widget.device?.pingPort.toString() ?? '80');
    _isExpanded = widget.device == null || !widget.device!.isValid;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _macController.dispose();
    _ipController.dispose();
    _portController.dispose();
    _pingPortController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isConfigured = widget.device?.isValid == true;

    return platformCard(
      margin: const EdgeInsets.all(16),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.computer,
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
                          'Wake-on-LAN Device',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isConfigured
                              ? widget.device!.name
                              : 'Configure your target device',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isConfigured)
                    Row(
                      children: [
                        IconButton(
                          onPressed: widget.onTestWol,
                          icon: Icon(
                            Icons.send,
                            color: theme.colorScheme.secondary,
                          ),
                          tooltip: 'Send Wake-on-LAN',
                        ),
                        Icon(
                          _isExpanded ? Icons.expand_less : Icons.expand_more,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                        ),
                      ],
                    )
                  else
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(
              height: 1,
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Device Name',
                        hintText: 'My Computer',
                        prefixIcon: const Icon(Icons.label_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a device name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _macController,
                      decoration: InputDecoration(
                        labelText: 'MAC Address',
                        hintText: '00:11:22:33:44:55',
                        prefixIcon: const Icon(Icons.network_check),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter MAC address';
                        }
                        if (!WakeOnLanService.isValidMacAddress(value)) {
                          return 'Invalid MAC address format';
                        }
                        return null;
                      },
                      onChanged: (value) {
                        if (value.length == 12 && !value.contains(':')) {
                          // Auto-format MAC address
                          final formatted =
                              WakeOnLanService.formatMacAddress(value);
                          if (formatted != value) {
                            _macController.value = TextEditingValue(
                              text: formatted,
                              selection: TextSelection.collapsed(
                                  offset: formatted.length),
                            );
                          }
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ipController,
                      decoration: InputDecoration(
                        labelText: 'IP Address',
                        hintText: '192.168.1.100',
                        prefixIcon: const Icon(Icons.location_on),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter IP address';
                        }
                        if (!_isValidIpAddress(value)) {
                          return 'Invalid IP address format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _portController,
                      decoration: InputDecoration(
                        labelText: 'WOL Port',
                        hintText: '9',
                        prefixIcon: const Icon(Icons.settings_ethernet),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        helperText: 'Port used for Wake-on-LAN (default: 9)',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter port number';
                        }
                        final port = int.tryParse(value);
                        if (port == null || port < 1 || port > 65535) {
                          return 'Port must be between 1 and 65535';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pingPortController,
                      decoration: InputDecoration(
                        labelText: 'Ping Port',
                        hintText: '80',
                        prefixIcon: const Icon(Icons.wifi_tethering),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        helperText:
                            'Port used to check if device is online (default: 80)',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter ping port number';
                        }
                        final port = int.tryParse(value);
                        if (port == null || port < 1 || port > 65535) {
                          return 'Port must be between 1 and 65535';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: platformButton(
                            text: 'Clear',
                            isPrimary: false,
                            onPressed: () {
                              _nameController.clear();
                              _macController.clear();
                              _ipController.clear();
                              _portController.text = '9';
                              _pingPortController.text = '80';
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 2,
                          child: platformButton(
                            text: 'Save Device',
                            onPressed: _saveDevice,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static bool _isValidIpAddress(String ip) {
    final regex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');
    if (!regex.hasMatch(ip)) return false;

    final parts = ip.split('.');
    for (final part in parts) {
      final value = int.tryParse(part);
      if (value == null || value < 0 || value > 255) return false;
    }
    return true;
  }

  WolDevice _buildDeviceFromFields() {
    return WolDevice(
      name: _nameController.text.trim(),
      macAddress: _macController.text.trim(),
      ipAddress: _ipController.text.trim(),
      port: int.tryParse(_portController.text.trim()) ?? 9,
      pingPort: int.tryParse(_pingPortController.text.trim()) ?? 80,
    );
  }

  void _saveDevice() {
    if (_formKey.currentState!.validate()) {
      final device = WolDevice(
        name: _nameController.text.trim(),
        macAddress: _macController.text.trim().toUpperCase(),
        ipAddress: _ipController.text.trim(),
        port: int.parse(_portController.text.trim()),
        pingPort: int.parse(_pingPortController.text.trim()),
      );

      widget.onSave(device);
      setState(() => _isExpanded = false);

      if (_isAndroid) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Text('Device "${device.name}" saved successfully'),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      }
    }
  }
}
