// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resume_submission_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$userResumeSubmissionsHash() =>
    r'bb510984961350cd9c6bb8cc0afc84d55e2d67cb';

/// See also [userResumeSubmissions].
@ProviderFor(userResumeSubmissions)
final userResumeSubmissionsProvider =
    AutoDisposeFutureProvider<List<ResumeSubmission>>.internal(
      userResumeSubmissions,
      name: r'userResumeSubmissionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$userResumeSubmissionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UserResumeSubmissionsRef =
    AutoDisposeFutureProviderRef<List<ResumeSubmission>>;
String _$userResumeSubmissionHash() =>
    r'a864436c18e635f0a88f81df2cbc4cf9cf4a3af1';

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

/// See also [userResumeSubmission].
@ProviderFor(userResumeSubmission)
const userResumeSubmissionProvider = UserResumeSubmissionFamily();

/// See also [userResumeSubmission].
class UserResumeSubmissionFamily extends Family<AsyncValue<ResumeSubmission>> {
  /// See also [userResumeSubmission].
  const UserResumeSubmissionFamily();

  /// See also [userResumeSubmission].
  UserResumeSubmissionProvider call(String resumeSubmissionId) {
    return UserResumeSubmissionProvider(resumeSubmissionId);
  }

  @override
  UserResumeSubmissionProvider getProviderOverride(
    covariant UserResumeSubmissionProvider provider,
  ) {
    return call(provider.resumeSubmissionId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'userResumeSubmissionProvider';
}

/// See also [userResumeSubmission].
class UserResumeSubmissionProvider
    extends AutoDisposeFutureProvider<ResumeSubmission> {
  /// See also [userResumeSubmission].
  UserResumeSubmissionProvider(String resumeSubmissionId)
    : this._internal(
        (ref) => userResumeSubmission(
          ref as UserResumeSubmissionRef,
          resumeSubmissionId,
        ),
        from: userResumeSubmissionProvider,
        name: r'userResumeSubmissionProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$userResumeSubmissionHash,
        dependencies: UserResumeSubmissionFamily._dependencies,
        allTransitiveDependencies:
            UserResumeSubmissionFamily._allTransitiveDependencies,
        resumeSubmissionId: resumeSubmissionId,
      );

  UserResumeSubmissionProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.resumeSubmissionId,
  }) : super.internal();

  final String resumeSubmissionId;

  @override
  Override overrideWith(
    FutureOr<ResumeSubmission> Function(UserResumeSubmissionRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: UserResumeSubmissionProvider._internal(
        (ref) => create(ref as UserResumeSubmissionRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        resumeSubmissionId: resumeSubmissionId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<ResumeSubmission> createElement() {
    return _UserResumeSubmissionProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UserResumeSubmissionProvider &&
        other.resumeSubmissionId == resumeSubmissionId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, resumeSubmissionId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin UserResumeSubmissionRef
    on AutoDisposeFutureProviderRef<ResumeSubmission> {
  /// The parameter `resumeSubmissionId` of this provider.
  String get resumeSubmissionId;
}

class _UserResumeSubmissionProviderElement
    extends AutoDisposeFutureProviderElement<ResumeSubmission>
    with UserResumeSubmissionRef {
  _UserResumeSubmissionProviderElement(super.provider);

  @override
  String get resumeSubmissionId =>
      (origin as UserResumeSubmissionProvider).resumeSubmissionId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
