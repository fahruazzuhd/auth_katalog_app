import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth/auth_models.dart';
import '../../data/auth/auth_repository.dart';

class ProfileNotifier extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() {
    return ref.read(authRepositoryProvider).fetchMe();
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).fetchMe(),
    );
  }
}

final profileProvider = AsyncNotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);
