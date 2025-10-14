import 'package:flutter/material.dart';
import 'package:dailynote/screens/category_management_screen.dart';
import 'package:dailynote/screens/data_management_screen.dart';
import 'package:dailynote/services/app_update_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  //UpdateInfo? _updateInfo;
  bool _isCheckingUpdate = false;

  @override
  void initState() {
    super.initState();
    //_checkForUpdates();
  }

  // Future<void> _checkForUpdates() async {
  //   setState(() {
  //     _isCheckingUpdate = true;
  //   });

  //   try {
  //     // For testing: use checkForUpdateSimulated(simulateUpdate: true) to see the update banner
  //     // For production: use checkForUpdate() to check real app stores
  //     final updateInfo = await AppUpdateService.instance.checkForUpdateSimulated(simulateUpdate: true);
  //     setState(() {
  //       _updateInfo = updateInfo;
  //       _isCheckingUpdate = false;
  //     });
  //   } catch (e) {
  //     setState(() {
  //       _isCheckingUpdate = false;
  //     });
  //     debugPrint('Error checking for updates: $e');
  //   }
  // }

  // Future<void> _openStore() async {
  //   try {
  //     if (kIsWeb) {
  //       // Can't open store on web
  //       return;
  //     }

  //     String storeUrl;
  //     if (Platform.isAndroid) {
  //       storeUrl = 'https://play.google.com/store/apps/details?id=${AppUpdateService.androidPackageName}';
  //     } else if (Platform.isIOS) {
  //       storeUrl = 'https://apps.apple.com/app/id${AppUpdateService.iosAppId}';
  //     } else {
  //       return;
  //     }

  //     final uri = Uri.parse(storeUrl);
  //     if (await canLaunchUrl(uri)) {
  //       await launchUrl(uri, mode: LaunchMode.externalApplication);
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Could not open store')),
  //       );
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.withOpacity(0.05),
              Colors.purple.withOpacity(0.05),
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // const SizedBox(height: 8),
            
            // // Update Available Banner
            // if (_updateInfo != null && _updateInfo!.hasUpdate)
            //   _buildUpdateBanner(),
            
            // if (_updateInfo != null && _updateInfo!.hasUpdate)
            //   const SizedBox(height: 16),
            
            // // App Settings Section
            _buildSectionHeader('App Settings', Icons.settings),
            const SizedBox(height: 12),
            
            _buildSettingsCard(
              context,
              icon: Icons.category,
              iconColor: Colors.cyan,
              title: 'Manage Categories',
              subtitle: 'Create, edit, and organize your note categories',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CategoryManagementScreen(),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 12),
            
            // Data Management Section
            _buildSectionHeader('Data Management', Icons.storage),
            const SizedBox(height: 12),
            
            _buildSettingsCard(
              context,
              icon: Icons.storage,
              iconColor: Colors.purple,
              title: 'Data',
              subtitle: 'Export and import your notes data',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DataManagementScreen(),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            // App Information Section
            _buildSectionHeader('About', Icons.info_outline),
            const SizedBox(height: 12),
            
            // _buildInfoCard(
            //   icon: Icons.info,
            //   iconColor: Colors.blue,
            //   title: 'App Version',
            //   value: _isCheckingUpdate 
            //       ? 'Checking...' 
            //       : _updateInfo?.currentVersion ?? '1.0.3',
            // ),
            
            const SizedBox(height: 12),
            
            // if (_updateInfo != null && _updateInfo!.hasUpdate)
            //   _buildInfoCard(
            //     icon: Icons.new_releases,
            //     iconColor: Colors.orange,
            //     title: 'Latest Version',
            //     value: _updateInfo!.latestVersion,
            //   ),
            
            // if (_updateInfo != null && _updateInfo!.hasUpdate)
            //   const SizedBox(height: 12),
            
            // _buildInfoCard(
            //   icon: Icons.update,
            //   iconColor: Colors.green,
            //   title: 'Last Updated',
            //   value: 'October 2025',
            // ),
          ],
        ),
      ),
    );
  }

  // Widget _buildUpdateBanner() {
  //   return Container(
  //     decoration: BoxDecoration(
  //       gradient: LinearGradient(
  //         colors: [Colors.orange.shade400, Colors.deepOrange.shade500],
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //       ),
  //       borderRadius: BorderRadius.circular(16),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.orange.withOpacity(0.3),
  //           blurRadius: 8,
  //           offset: const Offset(0, 4),
  //         ),
  //       ],
  //     ),
  //     child: Material(
  //       color: Colors.transparent,
  //       child: InkWell(
  //         onTap: _openStore,
  //         borderRadius: BorderRadius.circular(16),
  //         child: Padding(
  //           padding: const EdgeInsets.all(16.0),
  //           child: Row(
  //             children: [
  //               Container(
  //                 padding: const EdgeInsets.all(12),
  //                 decoration: BoxDecoration(
  //                   color: Colors.white.withOpacity(0.2),
  //                   borderRadius: BorderRadius.circular(12),
  //                 ),
  //                 child: const Icon(
  //                   Icons.system_update,
  //                   color: Colors.white,
  //                   size: 32,
  //                 ),
  //               ),
  //               const SizedBox(width: 16),
  //               Expanded(
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     const Text(
  //                       'Update Available! 🎉',
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontSize: 18,
  //                         fontWeight: FontWeight.bold,
  //                       ),
  //                     ),
  //                     const SizedBox(height: 4),
  //                     Text(
  //                       _updateInfo!.updateMessage,
  //                       style: TextStyle(
  //                         color: Colors.white.withOpacity(0.95),
  //                         fontSize: 14,
  //                         height: 1.3,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //               const SizedBox(width: 8),
  //               Container(
  //                 padding: const EdgeInsets.all(8),
  //                 decoration: BoxDecoration(
  //                   color: Colors.white,
  //                   borderRadius: BorderRadius.circular(8),
  //                 ),
  //                 child: const Icon(
  //                   Icons.arrow_forward,
  //                   color: Colors.orange,
  //                   size: 20,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey[700],
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
