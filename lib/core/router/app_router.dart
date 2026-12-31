import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import '../../data/models/technician.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/technician_list_screen.dart';
import '../../presentation/screens/technician_detail_screen.dart';
import '../../presentation/screens/add_technician_screen.dart';
import '../../presentation/screens/settings_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: HomeRoute.page, path: '/', initial: true),
        AutoRoute(page: TechnicianListRoute.page, path: '/technicians'),
        AutoRoute(page: TechnicianDetailRoute.page, path: '/technician'),
        AutoRoute(page: AddTechnicianRoute.page, path: '/add'),
        AutoRoute(page: SettingsRoute.page, path: '/settings'),
      ];
}
