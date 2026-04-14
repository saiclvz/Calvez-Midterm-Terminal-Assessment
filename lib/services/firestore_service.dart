import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import 'database_helper.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> syncTasks(String userId) async {
    try {
      final unsyncedTasks =
          await DatabaseHelper.instance.getUnsyncedTasks(userId);

      for (final Task task in unsyncedTasks) {
        await _db
            .collection('users')
            .doc(userId)
            .collection('tasks')
            .add(task.toFirestore());

        await DatabaseHelper.instance.markAsSynced(task.id!);
      }
    } catch (e) {
      throw 'Sync failed: $e';
    }
  }

  Stream<QuerySnapshot> getCloudTasks(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .orderBy('syncedAt', descending: true)
        .snapshots();
  }
}