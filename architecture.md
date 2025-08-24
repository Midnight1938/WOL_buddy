# wolbuddy App Architecture

## Overview
wolbuddy monitors WiFi connectivity for a specific network and sends Wake-on-LAN commands when the network reconnects after disconnection.

## Core Features
1. WiFi network monitoring with configurable target SSID
2. Connection status tracking with visual indicators
3. Wake-on-LAN command sending to specific IP/MAC addresses
4. Settings persistence for target network and device configuration
5. Real-time status updates and activity logs

## Architecture Components

### 1. Data Models (`/lib/models/`)
- `WifiStatus` - Connection state and network info
- `WolDevice` - Wake-on-LAN target device configuration
- `ActivityLog` - Historical connection events

### 2. Services (`/lib/services/`)
- `WifiMonitorService` - Monitors WiFi connectivity changes
- `WakeOnLanService` - Sends WOL magic packets
- `StorageService` - Handles local data persistence

### 3. State Management (`/lib/providers/`)
- `NetworkStatusProvider` - Manages WiFi connection state
- `SettingsProvider` - Handles app configuration

### 4. UI Screens (`/lib/screens/`)
- `HomePage` - Main monitoring dashboard
- `SettingsPage` - Configuration screen

### 5. UI Components (`/lib/widgets/`)
- `StatusCard` - Shows current connection state
- `ActivityList` - Displays recent events
- `DeviceConfigCard` - WOL device configuration

## Technical Implementation

### Dependencies
- `connectivity_plus` - Network connectivity monitoring
- `network_info_plus` - WiFi network information
- `shared_preferences` - Local storage
- `provider` - State management

### Key Workflows
1. **Monitoring Flow**: App continuously monitors WiFi status → Detects disconnection → Waits for reconnection → Triggers WOL
2. **Configuration Flow**: User sets target WiFi SSID and device IP/MAC → Settings saved locally
3. **Wake-on-LAN Flow**: Magic packet creation → UDP broadcast to target device

## File Structure
```
lib/
├── main.dart
├── theme.dart
├── models/
│   ├── wifi_status.dart
│   ├── wol_device.dart
│   └── activity_log.dart
├── services/
│   ├── wifi_monitor_service.dart
│   ├── wake_on_lan_service.dart
│   └── storage_service.dart
├── providers/
│   ├── network_status_provider.dart
│   └── settings_provider.dart
├── screens/
│   ├── home_page.dart
│   └── settings_page.dart
└── widgets/
    ├── status_card.dart
    ├── activity_list.dart
    └── device_config_card.dart
```