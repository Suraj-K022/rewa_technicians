import '../../presentation/providers/directory_provider.dart';
import '../router/app_router.dart';
import 'app_logger.dart';

enum DeepLinkTarget { home, technicians, add, settings }

class DeepLinkAction {
  final DeepLinkTarget target;
  final String? categoryId;
  final String? locality;
  final String? query;

  const DeepLinkAction({
    required this.target,
    this.categoryId,
    this.locality,
    this.query,
  });
}

class DeepLinkHandler {
  static DeepLinkAction parseUri(Uri uri) {
    var segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    // Handle GitHub Pages repo prefix (/rewa_technicians/...)
    if (segments.isNotEmpty && segments.first == 'rewa_technicians') {
      segments = segments.sublist(1);
    }

    // For custom scheme rewatech://technicians, "technicians" is the host.
    final routeKey = uri.scheme == 'rewatech'
        ? (uri.host.isNotEmpty
            ? uri.host
            : (segments.isNotEmpty ? segments.first : ''))
        : (segments.isNotEmpty ? segments.first : '');

    switch (routeKey) {
      case 'technicians':
        return DeepLinkAction(
          target: DeepLinkTarget.technicians,
          categoryId: uri.queryParameters['category'],
          locality: uri.queryParameters['area'],
          query: uri.queryParameters['q'],
        );
      case 'add':
        return const DeepLinkAction(target: DeepLinkTarget.add);
      case 'settings':
        return const DeepLinkAction(target: DeepLinkTarget.settings);
      default:
        return const DeepLinkAction(target: DeepLinkTarget.home);
    }
  }

  static void handleUri(
    Uri uri,
    AppRouter router,
    DirectoryProvider provider,
  ) {
    final action = parseUri(uri);
    AppLogger.i('Handling deep link: $uri -> ${action.target}');

    switch (action.target) {
      case DeepLinkTarget.technicians:
        provider.resetFilters();
        if (action.categoryId != null && action.categoryId!.isNotEmpty) {
          provider.setCategory(action.categoryId!);
        }
        if (action.locality != null && action.locality!.isNotEmpty) {
          provider.setLocality(action.locality!);
        }
        if (action.query != null && action.query!.isNotEmpty) {
          provider.setSearchQuery(action.query!);
        }
        router.push(const TechnicianListRoute());
      case DeepLinkTarget.add:
        router.push(const AddTechnicianRoute());
      case DeepLinkTarget.settings:
        router.push(const SettingsRoute());
      case DeepLinkTarget.home:
        router.popUntilRoot();
    }
  }
}
