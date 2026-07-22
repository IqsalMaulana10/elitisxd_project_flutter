import '../models/user_model.dart';

/// Data dummy user untuk pengembangan frontend.
class MockUsers {
  MockUsers._();

  static final UserModel dummyUser = UserModel(
    id: 1,
    username: 'filmfanatic',
    email: 'user@elitisxd.com',
    role: 'user',
    avatar: 'https://i.pravatar.cc/150?img=3',
  );

  static final UserModel dummyAdmin = UserModel(
    id: 2,
    username: 'admin_elite',
    email: 'admin@elitisxd.com',
    role: 'admin',
    avatar: 'https://i.pravatar.cc/150?img=8',
  );

  static final List<UserModel> allUsers = [
    dummyUser,
    dummyAdmin,
    UserModel(
      id: 3,
      username: 'cinephile99',
      email: 'cinephile@email.com',
      role: 'user',
      avatar: 'https://i.pravatar.cc/150?img=12',
    ),
    UserModel(
      id: 4,
      username: 'movie_addict',
      email: 'movieaddict@email.com',
      role: 'user',
      avatar: 'https://i.pravatar.cc/150?img=25',
    ),
    UserModel(
      id: 5,
      username: 'reel_reviewer',
      email: 'reviewer@email.com',
      role: 'user',
      avatar: 'https://i.pravatar.cc/150?img=33',
    ),
  ];

  /// Dummy login: cek email & password sederhana.
  static UserModel? login(String email, String password) {
    if (email == 'admin@elitisxd.com' && password == '123456') {
      return dummyAdmin;
    }
    if (email == 'user@elitisxd.com' && password == '123456') {
      return dummyUser;
    }
    // Terima semua email/password lain sebagai user biasa (untuk demo)
    if (email.isNotEmpty && password.length >= 6) {
      return UserModel(
        id: 99,
        username: email.split('@').first,
        email: email,
        role: 'user',
        avatar: null,
      );
    }
    return null;
  }
}
