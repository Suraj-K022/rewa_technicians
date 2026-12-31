import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/rewa_data.dart';
import '../../core/utils/app_toast.dart';
import '../../core/utils/launch_helper.dart';
import '../providers/directory_provider.dart';

@RoutePage()
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isHindi = context.select<DirectoryProvider, bool>((p) => p.isHindi);
    final isDarkMode =
        context.select<DirectoryProvider, bool>((p) => p.isDarkMode);

    return Scaffold(
      appBar: AppBar(title: Text(isHindi ? 'सेटिंग्स' : 'Settings')),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.translate),
                  title: Text(isHindi ? 'हिंदी भाषा' : 'Hindi Language (हिंदी)'),
                  subtitle: Text(
                    isHindi
                        ? 'ऐप की भाषा बदलें'
                        : 'Switch between English & Hindi',
                  ),
                  value: isHindi,
                  onChanged: (_) =>
                      context.read<DirectoryProvider>().toggleLanguage(),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(isHindi ? 'डार्क मोड' : 'Dark Mode'),
                  subtitle: Text(
                    isHindi
                        ? 'डार्क या लाइट थीम चुनें'
                        : 'Switch between Light & Dark theme',
                  ),
                  value: isDarkMode,
                  onChanged: (_) =>
                      context.read<DirectoryProvider>().toggleDarkMode(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.refresh),
                  title:
                      Text(isHindi ? 'सूची अपडेट करें' : 'Refresh Directory Now'),
                  subtitle: Text(
                    isHindi
                        ? 'ताज़ा मिस्त्री सूची डाउनलोड करें'
                        : 'Fetch latest verified contacts',
                  ),
                  onTap: () async {
                    await context
                        .read<DirectoryProvider>()
                        .loadTechnicians(forceRefresh: true);
                    await AppToast.success(
                      isHindi ? 'सूची अपडेट हो गई' : 'Directory updated',
                    );
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.share),
                  title: Text(
                    isHindi ? 'ऐप साझा करें' : 'Share App with Neighbors',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => LaunchHelper.shareApp(isHindi),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(isHindi ? 'गोपनीयता नीति' : 'Privacy Policy'),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => launchUrl(
                    Uri.parse(RewaData.privacyPolicyUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
