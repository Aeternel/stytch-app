// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [ClosetScreen]
class ClosetRoute extends PageRouteInfo<void> {
  const ClosetRoute({List<PageRouteInfo>? children})
    : super(ClosetRoute.name, initialChildren: children);

  static const String name = 'ClosetRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ClosetScreen();
    },
  );
}

/// generated route for
/// [ComposeScreen]
class ComposeRoute extends PageRouteInfo<void> {
  const ComposeRoute({List<PageRouteInfo>? children})
    : super(ComposeRoute.name, initialChildren: children);

  static const String name = 'ComposeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ComposeScreen();
    },
  );
}

/// generated route for
/// [EventDetailsScreen]
class EventDetailsRoute extends PageRouteInfo<EventDetailsRouteArgs> {
  EventDetailsRoute({
    Key? key,
    required String slug,
    List<PageRouteInfo>? children,
  }) : super(
         EventDetailsRoute.name,
         args: EventDetailsRouteArgs(key: key, slug: slug),
         initialChildren: children,
       );

  static const String name = 'EventDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventDetailsRouteArgs>();
      return EventDetailsScreen(key: args.key, slug: args.slug);
    },
  );
}

class EventDetailsRouteArgs {
  const EventDetailsRouteArgs({this.key, required this.slug});

  final Key? key;

  final String slug;

  @override
  String toString() {
    return 'EventDetailsRouteArgs{key: $key, slug: $slug}';
  }
}

/// generated route for
/// [EventsScreen]
class EventsRoute extends PageRouteInfo<void> {
  const EventsRoute({List<PageRouteInfo>? children})
    : super(EventsRoute.name, initialChildren: children);

  static const String name = 'EventsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const EventsScreen();
    },
  );
}

/// generated route for
/// [FeedScreen]
class FeedRoute extends PageRouteInfo<void> {
  const FeedRoute({List<PageRouteInfo>? children})
    : super(FeedRoute.name, initialChildren: children);

  static const String name = 'FeedRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const FeedScreen();
    },
  );
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginScreen();
    },
  );
}

/// generated route for
/// [NotificationsScreen]
class NotificationsRoute extends PageRouteInfo<void> {
  const NotificationsRoute({List<PageRouteInfo>? children})
    : super(NotificationsRoute.name, initialChildren: children);

  static const String name = 'NotificationsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationsScreen();
    },
  );
}

/// generated route for
/// [ProfileScreen]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfileScreen();
    },
  );
}

/// generated route for
/// [RackDetailsScreen]
class RackDetailsRoute extends PageRouteInfo<RackDetailsRouteArgs> {
  RackDetailsRoute({
    Key? key,
    required RackCollection rack,
    List<PageRouteInfo>? children,
  }) : super(
         RackDetailsRoute.name,
         args: RackDetailsRouteArgs(key: key, rack: rack),
         initialChildren: children,
       );

  static const String name = 'RackDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<RackDetailsRouteArgs>();
      return RackDetailsScreen(key: args.key, rack: args.rack);
    },
  );
}

class RackDetailsRouteArgs {
  const RackDetailsRouteArgs({this.key, required this.rack});

  final Key? key;

  final RackCollection rack;

  @override
  String toString() {
    return 'RackDetailsRouteArgs{key: $key, rack: $rack}';
  }
}

/// generated route for
/// [RegisterScreen]
class RegisterRoute extends PageRouteInfo<void> {
  const RegisterRoute({List<PageRouteInfo>? children})
    : super(RegisterRoute.name, initialChildren: children);

  static const String name = 'RegisterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RegisterScreen();
    },
  );
}

/// generated route for
/// [SearchScreen]
class SearchRoute extends PageRouteInfo<void> {
  const SearchRoute({List<PageRouteInfo>? children})
    : super(SearchRoute.name, initialChildren: children);

  static const String name = 'SearchRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SearchScreen();
    },
  );
}

/// generated route for
/// [ShellScreen]
class ShellRoute extends PageRouteInfo<void> {
  const ShellRoute({List<PageRouteInfo>? children})
    : super(ShellRoute.name, initialChildren: children);

  static const String name = 'ShellRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ShellScreen();
    },
  );
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}

/// generated route for
/// [StitchDetailScreen]
class StitchDetailRoute extends PageRouteInfo<StitchDetailRouteArgs> {
  StitchDetailRoute({
    Key? key,
    required int stitchId,
    FeedStitch? initialStitch,
    List<PageRouteInfo>? children,
  }) : super(
         StitchDetailRoute.name,
         args: StitchDetailRouteArgs(
           key: key,
           stitchId: stitchId,
           initialStitch: initialStitch,
         ),
         initialChildren: children,
       );

  static const String name = 'StitchDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<StitchDetailRouteArgs>();
      return StitchDetailScreen(
        key: args.key,
        stitchId: args.stitchId,
        initialStitch: args.initialStitch,
      );
    },
  );
}

class StitchDetailRouteArgs {
  const StitchDetailRouteArgs({
    this.key,
    required this.stitchId,
    this.initialStitch,
  });

  final Key? key;

  final int stitchId;

  final FeedStitch? initialStitch;

  @override
  String toString() {
    return 'StitchDetailRouteArgs{key: $key, stitchId: $stitchId, initialStitch: $initialStitch}';
  }
}
