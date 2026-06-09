import '../../../../core/utils/either.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  Future<Result<AuthResult>> register({
    required String email,
    required String password,
    required String name,
  });

  Future<Result<AuthResult>> login({
    required String email,
    required String password,
  });

  Future<Result<User>> getCurrentUser();

  Future<Result<void>> logout();

  Future<Result<bool>> isLoggedIn();
}
