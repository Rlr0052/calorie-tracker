import 'package:drift/drift.dart';
import 'package:calorie_tracker/data/database.dart';
import 'package:calorie_tracker/data/tables/users.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  Future<User?> getUser(String firebaseUid) async {
    return (select(users)..where((t) => t.firebaseUid.equals(firebaseUid)))
        .getSingleOrNull();
  }

  Stream<User?> watchUser(String firebaseUid) {
    return (select(users)..where((t) => t.firebaseUid.equals(firebaseUid)))
        .watchSingleOrNull();
  }

  Future<void> upsertUser(String firebaseUid, UsersCompanion user) async {
    final existing = await getUser(firebaseUid);
    if (existing != null) {
      await (update(users)..where((t) => t.firebaseUid.equals(firebaseUid)))
          .write(user.copyWith(updatedAt: Value(DateTime.now())));
    } else {
      await into(users).insert(
        user.copyWith(
          firebaseUid: Value(firebaseUid),
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> deleteUser(String firebaseUid) async {
    await (delete(users)..where((t) => t.firebaseUid.equals(firebaseUid))).go();
  }
}
