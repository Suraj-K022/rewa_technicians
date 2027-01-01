// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AddTechnicianScreen]
class AddTechnicianRoute extends PageRouteInfo<void> {
  const AddTechnicianRoute({List<PageRouteInfo>? children})
      : super(AddTechnicianRoute.name, initialChildren: children);

  static const String name = 'AddTechnicianRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AddTechnicianScreen();
    },
  );
}

/// generated route for
/// [HomeScreen]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
      : super(HomeRoute.name, initialChildren: children);

  static const String name = 'HomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const HomeScreen();
    },
  );
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
      : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsScreen();
    },
  );
}

/// generated route for
/// [TechnicianDetailScreen]
class TechnicianDetailRoute extends PageRouteInfo<TechnicianDetailRouteArgs> {
  TechnicianDetailRoute({
    Key? key,
    required Technician technician,
    List<PageRouteInfo>? children,
  }) : super(
          TechnicianDetailRoute.name,
          args: TechnicianDetailRouteArgs(key: key, technician: technician),
          initialChildren: children,
        );

  static const String name = 'TechnicianDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TechnicianDetailRouteArgs>();
      return TechnicianDetailScreen(
        key: args.key,
        technician: args.technician,
      );
    },
  );
}

class TechnicianDetailRouteArgs {
  const TechnicianDetailRouteArgs({this.key, required this.technician});

  final Key? key;

  final Technician technician;

  @override
  String toString() {
    return 'TechnicianDetailRouteArgs{key: $key, technician: $technician}';
  }
}

/// generated route for
/// [TechnicianListScreen]
class TechnicianListRoute extends PageRouteInfo<void> {
  const TechnicianListRoute({List<PageRouteInfo>? children})
      : super(TechnicianListRoute.name, initialChildren: children);

  static const String name = 'TechnicianListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const TechnicianListScreen();
    },
  );
}

