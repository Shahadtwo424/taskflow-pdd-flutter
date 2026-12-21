import 'package:cloud_firestore/cloud_firestore.dart';

abstract class RepositoryContract<T> {
  CollectionReference<Map<String, dynamic>> get collection;

  Stream<T?> watchById(String id);
  Stream<List<T>> watchAll();
  Future<T?> getById(String id);
  Future<void> create(String id, T value);
  Future<void> update(String id, T value);
  Future<void> delete(String id);
}
