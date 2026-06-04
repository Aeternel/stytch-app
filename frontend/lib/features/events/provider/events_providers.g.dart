// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$activeEventsHash() => r'fbd0a8ce773e8bd656cd62427cec0f58b9018036';

/// See also [activeEvents].
@ProviderFor(activeEvents)
final activeEventsProvider =
    AutoDisposeFutureProvider<List<RunwayEvent>>.internal(
      activeEvents,
      name: r'activeEventsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$activeEventsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveEventsRef = AutoDisposeFutureProviderRef<List<RunwayEvent>>;
String _$upcomingEventsHash() => r'4cff87ccbe2a286c3a6d68a29739f54c0c2ae021';

/// See also [upcomingEvents].
@ProviderFor(upcomingEvents)
final upcomingEventsProvider =
    AutoDisposeFutureProvider<List<RunwayEvent>>.internal(
      upcomingEvents,
      name: r'upcomingEventsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$upcomingEventsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UpcomingEventsRef = AutoDisposeFutureProviderRef<List<RunwayEvent>>;
String _$eventDetailsHash() => r'35a80f753540178361eeecc026f8a85651518f71';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [eventDetails].
@ProviderFor(eventDetails)
const eventDetailsProvider = EventDetailsFamily();

/// See also [eventDetails].
class EventDetailsFamily extends Family<AsyncValue<RunwayEvent>> {
  /// See also [eventDetails].
  const EventDetailsFamily();

  /// See also [eventDetails].
  EventDetailsProvider call(String slug) {
    return EventDetailsProvider(slug);
  }

  @override
  EventDetailsProvider getProviderOverride(
    covariant EventDetailsProvider provider,
  ) {
    return call(provider.slug);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'eventDetailsProvider';
}

/// See also [eventDetails].
class EventDetailsProvider extends AutoDisposeFutureProvider<RunwayEvent> {
  /// See also [eventDetails].
  EventDetailsProvider(String slug)
    : this._internal(
        (ref) => eventDetails(ref as EventDetailsRef, slug),
        from: eventDetailsProvider,
        name: r'eventDetailsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$eventDetailsHash,
        dependencies: EventDetailsFamily._dependencies,
        allTransitiveDependencies:
            EventDetailsFamily._allTransitiveDependencies,
        slug: slug,
      );

  EventDetailsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.slug,
  }) : super.internal();

  final String slug;

  @override
  Override overrideWith(
    FutureOr<RunwayEvent> Function(EventDetailsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: EventDetailsProvider._internal(
        (ref) => create(ref as EventDetailsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        slug: slug,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<RunwayEvent> createElement() {
    return _EventDetailsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is EventDetailsProvider && other.slug == slug;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, slug.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin EventDetailsRef on AutoDisposeFutureProviderRef<RunwayEvent> {
  /// The parameter `slug` of this provider.
  String get slug;
}

class _EventDetailsProviderElement
    extends AutoDisposeFutureProviderElement<RunwayEvent>
    with EventDetailsRef {
  _EventDetailsProviderElement(super.provider);

  @override
  String get slug => (origin as EventDetailsProvider).slug;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
