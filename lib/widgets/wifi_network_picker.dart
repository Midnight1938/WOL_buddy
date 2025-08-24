import 'package:flutter/material.dart';
import 'package:wifi_scan/wifi_scan.dart';
import 'package:wolbuddy/services/wifi_scanner_service.dart';

class WiFiNetworkPicker extends StatefulWidget {
  final String? initialValue;
  final Function(String) onNetworkSelected;

  const WiFiNetworkPicker({
    super.key,
    this.initialValue,
    required this.onNetworkSelected,
  });

  @override
  State<WiFiNetworkPicker> createState() => _WiFiNetworkPickerState();
}

class _WiFiNetworkPickerState extends State<WiFiNetworkPicker> {
  final WiFiScannerService _scannerService = WiFiScannerService();
  List<WiFiAccessPoint>? _networks;
  bool _isScanning = false;
  String? _error;
  String? _selectedNetwork;
  final TextEditingController _manualSsidController = TextEditingController();
  final bool canGetWifiName =
      false; // Set this based on platform/network_info_plus support

  @override
  void initState() {
    super.initState();
    _selectedNetwork = widget.initialValue;
    _scanNetworks();
  }

  @override
  void dispose() {
    _manualSsidController.dispose();
    super.dispose();
  }

  Future<void> _scanNetworks() async {
    setState(() {
      _isScanning = true;
      _error = null;
    });

    try {
      final networks = await _scannerService.scanNetworks();
      setState(() {
        _networks = networks;
        _isScanning = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isScanning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Target WiFi Network',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            if (!_isScanning)
              TextButton.icon(
                onPressed: _scanNetworks,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Scan'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _buildContent(),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isScanning) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Scanning for networks...'),
          ],
        ),
      );
    }
    List<Widget> children = [];
    if (_error != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.error_outline,
                      color: Colors.red.shade600, size: 20),
                  const SizedBox(width: 8),
                  const Text('Scan failed'),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _error!,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _scanNetworks,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    } else if (_networks?.isEmpty ?? true) {
      children.add(
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('No networks found'),
        ),
      );
    } else {
      if (_selectedNetwork != null &&
          !_networks!.any((n) => n.ssid == _selectedNetwork)) {
        children.add(_buildCustomNetworkTile());
      }
      children.addAll(_networks!.map(_buildNetworkTile));
    }
    // Always show manual entry button
    children.add(_buildManualEntryButton());
    return Column(children: children);
  }

  Widget _buildCustomNetworkTile() {
    return ListTile(
      leading: const Icon(Icons.wifi_outlined),
      title: Text(_selectedNetwork!),
      subtitle: const Text('Custom network'),
      trailing: Radio<String>(
        value: _selectedNetwork!,
        groupValue: _selectedNetwork,
        onChanged: (value) {
          setState(() => _selectedNetwork = value);
          if (value != null) widget.onNetworkSelected(value);
        },
      ),
      onTap: () {
        setState(() => _selectedNetwork = _selectedNetwork);
        widget.onNetworkSelected(_selectedNetwork!);
      },
    );
  }

  Widget _buildNetworkTile(WiFiAccessPoint network) {
    final signalBars = _scannerService.getSignalBars(network.level);

    return ListTile(
      leading: Icon(
        _getWiFiIcon(signalBars),
        color: _getSignalColor(signalBars),
      ),
      title: Text(network.ssid),
      subtitle: Row(
        children: [
          Icon(
            network.capabilities.contains('WPA') ||
                    network.capabilities.contains('WEP')
                ? Icons.lock_outline
                : Icons.lock_open_outlined,
            size: 14,
            color: Colors.grey.shade600,
          ),
          const SizedBox(width: 4),
          Text(
            '${network.level} dBm • ${_scannerService.getSignalStrength(network.level)}',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
      trailing: Radio<String>(
        value: network.ssid,
        groupValue: _selectedNetwork,
        onChanged: (value) {
          setState(() => _selectedNetwork = value);
          if (value != null) widget.onNetworkSelected(value);
        },
      ),
      onTap: () {
        setState(() => _selectedNetwork = network.ssid);
        widget.onNetworkSelected(network.ssid);
      },
    );
  }

  Widget _buildManualEntryButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextButton.icon(
        icon: const Icon(Icons.edit),
        label: const Text('Enter SSID manually'),
        onPressed: () async {
          final ssid = await showDialog<String>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Enter SSID'),
              content: TextField(
                controller: _manualSsidController,
                decoration: const InputDecoration(hintText: 'SSID'),
                autofocus: true,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final value = _manualSsidController.text.trim();
                    if (value.isNotEmpty) {
                      Navigator.of(context).pop(value);
                    }
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
          if (ssid != null && ssid.isNotEmpty) {
            setState(() {
              _selectedNetwork = ssid;
            });
            widget.onNetworkSelected(ssid);
          }
        },
      ),
    );
  }

  IconData _getWiFiIcon(int bars) {
    switch (bars) {
      case 4:
        return Icons.wifi_rounded;
      case 3:
        return Icons.wifi_rounded;
      case 2:
        return Icons.wifi_2_bar_rounded;
      case 1:
        return Icons.wifi_1_bar_rounded;
      default:
        return Icons.wifi_off_rounded;
    }
  }

  Color _getSignalColor(int bars) {
    if (bars >= 3) return Colors.green;
    if (bars >= 2) return Colors.orange;
    return Colors.red;
  }
}
