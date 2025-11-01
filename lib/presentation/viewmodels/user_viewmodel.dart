import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/usecases/get_users_usecase.dart';
import '../../domain/usecases/get_user_by_id_usecase.dart';
import '../state/user_state.dart';

class UserViewModel extends StateNotifier<UserState> {
  final GetUsersUseCase getUsersUseCase;
  final GetUserByIdUseCase getUserByIdUseCase;

  UserViewModel({
    required this.getUsersUseCase,
    required this.getUserByIdUseCase,
  }) : super(const UserState());

  Future<void> loadUsers() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final users = await getUsersUseCase();
      state = state.copyWith(
        isLoading: false,
        users: users,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load users: $e',
      );
    }
  }

  Future<void> loadUserById(String userId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await getUserByIdUseCase(userId);
      state = state.copyWith(
        isLoading: false,
        selectedUser: user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load user: $e',
      );
    }
  }

  void selectUser(String userId) {
    final user = state.users.firstWhere(
      (user) => user.id == userId,
      orElse: () => state.users.first,
    );
    state = state.copyWith(selectedUser: user);
  }
}

final userViewModelProvider = StateNotifierProvider<UserViewModel, UserState>((ref) {
  final repository = UserRepositoryImpl();
  return UserViewModel(
    getUsersUseCase: GetUsersUseCase(repository: repository),
    getUserByIdUseCase: GetUserByIdUseCase(repository: repository),
  );
});
