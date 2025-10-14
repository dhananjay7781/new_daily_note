// import 'package:flutter/foundation.dart';
// import 'package:package_info_plus/package_info_plus.dart';
// import 'dart:io' show Platform;
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class AppUpdateService {
//   static final AppUpdateService instance = AppUpdateService._init();
//   AppUpdateService._init();

//   // Update these with your actual app IDs
//   static const String androidPackageName = 'com.dhananjay.dailynote.personal';
//   static const String iosAppId = 'YOUR_IOS_APP_ID'; // Update when published

//   Future<UpdateInfo> checkForUpdate() async {
//     try {
//       final packageInfo = await PackageInfo.fromPlatform();
//       final currentVersion = packageInfo.version;

//       // For web, we can't check app store versions
//       if (kIsWeb) {
//         return UpdateInfo(
//           hasUpdate: false,
//           currentVersion: currentVersion,
//           latestVersion: currentVersion,
//           updateMessage: '',
//         );
//       }

//       String? latestVersion;
      
//       if (Platform.isAndroid) {
//         latestVersion = await _checkAndroidVersion();
//       } else if (Platform.isIOS) {
//         latestVersion = await _checkiOSVersion();
//       }

//       if (latestVersion == null) {
//         return UpdateInfo(
//           hasUpdate: false,
//           currentVersion: currentVersion,
//           latestVersion: currentVersion,
//           updateMessage: '',
//         );
//       }

//       // Compare versions
//       final hasUpdate = _isNewerVersion(latestVersion, currentVersion);
      
//       String updateMessage = '';
//       if (hasUpdate) {
//         updateMessage = 'New app update available! Update to version $latestVersion to get the latest features and exciting improvements.';
//       }

//       return UpdateInfo(
//         hasUpdate: hasUpdate,
//         currentVersion: currentVersion,
//         latestVersion: latestVersion,
//         updateMessage: updateMessage,
//       );
//     } catch (e) {
//       print('Error checking for update: $e');
//       return UpdateInfo(
//         hasUpdate: false,
//         currentVersion: '1.0.3',
//         latestVersion: '1.0.3',
//         updateMessage: '',
//       );
//     }
//   }

//   Future<String?> _checkAndroidVersion() async {
//     try {
//       // Check Google Play Store for latest version
//       final response = await http.get(
//         Uri.parse('https://play.google.com/store/apps/details?id=$androidPackageName'),
//       ).timeout(const Duration(seconds: 5));

//       if (response.statusCode == 200) {
//         // Parse HTML to find version (this is a simplified approach)
//         // In production, you might want to use a more robust solution
//         final versionMatch = RegExp(r'Current Version<\/div><span class="htlgb"><div class="IQ1z0d"><span class="htlgb">([0-9.]+)<\/span>').firstMatch(response.body);
//         if (versionMatch != null) {
//           return versionMatch.group(1);
//         }
//       }
//     } catch (e) {
//       print('Error checking Android version: $e');
//     }
//     return null;
//   }

//   Future<String?> _checkiOSVersion() async {
//     try {
//       // Check App Store for latest version
//       final response = await http.get(
//         Uri.parse('https://itunes.apple.com/lookup?id=$iosAppId'),
//       ).timeout(const Duration(seconds: 5));

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['resultCount'] > 0) {
//           return data['results'][0]['version'];
//         }
//       }
//     } catch (e) {
//       print('Error checking iOS version: $e');
//     }
//     return null;
//   }

//   bool _isNewerVersion(String storeVersion, String currentVersion) {
//     try {
//       final storeParts = storeVersion.split('.').map(int.parse).toList();
//       final currentParts = currentVersion.split('.').map(int.parse).toList();

//       // Ensure both have same length
//       while (storeParts.length < currentParts.length) {
//         storeParts.add(0);
//       }
//       while (currentParts.length < storeParts.length) {
//         currentParts.add(0);
//       }

//       // Compare version numbers
//       for (int i = 0; i < storeParts.length; i++) {
//         if (storeParts[i] > currentParts[i]) {
//           return true;
//         } else if (storeParts[i] < currentParts[i]) {
//           return false;
//         }
//       }
//       return false;
//     } catch (e) {
//       print('Error comparing versions: $e');
//       return false;
//     }
//   }

//   // Simulated check for testing (when app is not published yet)
//   Future<UpdateInfo> checkForUpdateSimulated({bool simulateUpdate = false}) async {
//     try {
//       final packageInfo = await PackageInfo.fromPlatform();
//       final currentVersion = packageInfo.version;

//       if (simulateUpdate) {
//         // Simulate a newer version available
//         return UpdateInfo(
//           hasUpdate: true,
//           currentVersion: currentVersion,
//           latestVersion: '1.0.4',
//           updateMessage: 'New app update available! Update to version 1.0.4 to get the latest features and exciting improvements.',
//         );
//       }

//       return UpdateInfo(
//         hasUpdate: false,
//         currentVersion: currentVersion,
//         latestVersion: currentVersion,
//         updateMessage: '',
//       );
//     } catch (e) {
//       return UpdateInfo(
//         hasUpdate: false,
//         currentVersion: '1.0.3',
//         latestVersion: '1.0.3',
//         updateMessage: '',
//       );
//     }
//   }
// }

// class UpdateInfo {
//   final bool hasUpdate;
//   final String currentVersion;
//   final String latestVersion;
//   final String updateMessage;

//   UpdateInfo({
//     required this.hasUpdate,
//     required this.currentVersion,
//     required this.latestVersion,
//     required this.updateMessage,
//   });
// }
