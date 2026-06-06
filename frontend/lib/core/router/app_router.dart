import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/closet/presentation/closet_screen.dart';
import '../../features/create/presentation/compose_screen.dart';
import '../../features/events/presentation/event_details_screen.dart';
import '../../features/events/presentation/events_screen.dart';
import '../../features/feed/model/feed_stitch.dart';
import '../../features/feed/presentation/feed_screen.dart';
import '../../features/feed/presentation/stitch_detail_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/racks/presentation/rack_details_screen.dart';
import '../../features/racks/model/rack_collection.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/shell/presentation/shell_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    CustomRoute(
      page: SplashRoute.page,
      initial: true,
      transitionsBuilder: TransitionsBuilders.fadeIn,
      durationInMilliseconds: 450,
    ),
    CustomRoute(
      page: LoginRoute.page,
      transitionsBuilder: TransitionsBuilders.slideLeftWithFade,
      durationInMilliseconds: 350,
    ),
    CustomRoute(
      page: RegisterRoute.page,
      transitionsBuilder: TransitionsBuilders.slideLeftWithFade,
      durationInMilliseconds: 350,
    ),
    CustomRoute(
      page: SearchRoute.page,
      transitionsBuilder: TransitionsBuilders.slideLeftWithFade,
      durationInMilliseconds: 280,
    ),
    AutoRoute(
      page: ShellRoute.page,
      children: [
        AutoRoute(page: FeedRoute.page, path: 'thread', initial: true),
        AutoRoute(page: ComposeRoute.page, path: 'compose'),
        AutoRoute(page: EventsRoute.page, path: 'runways'),
        AutoRoute(page: NotificationsRoute.page, path: 'alerts'),
        AutoRoute(page: ClosetRoute.page, path: 'closet'),
        AutoRoute(page: ProfileRoute.page, path: 'profile'),
      ],
    ),
    CustomRoute(
      page: EventDetailsRoute.page,
      transitionsBuilder: TransitionsBuilders.slideBottom,
      durationInMilliseconds: 350,
    ),
    CustomRoute(
      page: RackDetailsRoute.page,
      transitionsBuilder: TransitionsBuilders.slideBottom,
      durationInMilliseconds: 350,
    ),
    CustomRoute(
      page: StitchDetailRoute.page,
      transitionsBuilder: TransitionsBuilders.slideLeftWithFade,
      durationInMilliseconds: 280,
    ),
  ];
}
