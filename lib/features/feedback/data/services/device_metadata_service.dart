import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DeviceMetadata {
  const DeviceMetadata({
    this.manufacturer,
    this.model,
    this.os,
    this.osVersion,
    this.appVersion,
  });

  final String? manufacturer;
  final String? model;
  final String? os;
  final String? osVersion;
  final String? appVersion;
}

abstract interface class DeviceMetadataService {
  Future<DeviceMetadata> capture();
}

class DeviceMetadataServiceImpl implements DeviceMetadataService {
  DeviceMetadataServiceImpl({DeviceInfoPlugin? deviceInfoPlugin})
      : _deviceInfoPlugin = deviceInfoPlugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _deviceInfoPlugin;

  @override
  Future<DeviceMetadata> capture() async {
    String? manufacturer;
    String? model;
    String? os;
    String? osVersion;
    String? appVersion;

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion = '${packageInfo.version}+${packageInfo.buildNumber}';
    } catch (_) {}

    try {
      if (Platform.isAndroid) {
        final info = await _deviceInfoPlugin.androidInfo;
        manufacturer = info.manufacturer;
        model = info.model;
        os = 'Android';
        osVersion = info.version.release;
      } else if (Platform.isIOS) {
        final info = await _deviceInfoPlugin.iosInfo;
        manufacturer = 'Apple';
        model = info.utsname.machine;
        os = 'iOS';
        osVersion = info.systemVersion;
      } else {
        os = Platform.operatingSystem;
        osVersion = Platform.operatingSystemVersion;
      }
    } catch (_) {}

    return DeviceMetadata(
      manufacturer: manufacturer,
      model: model,
      os: os,
      osVersion: osVersion,
      appVersion: appVersion,
    );
  }
}
