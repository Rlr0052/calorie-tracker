import 'package:drift/drift.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/daos/user_dao.dart';
import 'package:calorie_tracker/models/user_profile.dart';

class UserProfileService {
  final UserDao _userDao;
  final String uid;

  UserProfileService(AppDatabase db, {required this.uid}) : _userDao = db.userDao;

  Future<bool> saveProfile(UserProfile profile) async {
    try {
      await _userDao.upsertUser(
        uid,
        UsersCompanion(
          age: Value(profile.age),
          height: Value(profile.height),
          weight: Value(profile.weight),
          gender: Value(profile.gender),
        ),
      );
      return true;
    } catch (e) {
      print('Помилка збереження профілю: $e');
      return false;
    }
  }

  Future<UserProfile> loadProfile() async {
    try {
      final user = await _userDao.getUser(uid);
      if (user == null) return UserProfile();
      return UserProfile(
        age: user.age,
        height: user.height,
        weight: user.weight,
        gender: user.gender,
      );
    } catch (e) {
      print('Помилка завантаження профілю: $e');
      return UserProfile();
    }
  }

  Future<bool> clearProfile() async {
    try {
      await _userDao.deleteUser(uid);
      return true;
    } catch (e) {
      return false;
    }
  }
}
