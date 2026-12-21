import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/collection_names.dart';
import '../models/category_model.dart';
import '../models/milestone_model.dart';
import '../models/project_member_model.dart';
import '../models/project_model.dart';
import '../models/workspace_model.dart';

class ProjectRepository {
  ProjectRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<WorkspaceModel>> watchWorkspaces() {
    return _firestore
        .collection(CollectionNames.workspaces)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WorkspaceModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<CategoryModel>> watchCategories(String? workspaceId) {
    Query<Map<String, dynamic>> query = _firestore.collection(
      CollectionNames.categories,
    );
    if (workspaceId != null) {
      query = query.where('workspaceId', isEqualTo: workspaceId);
    }
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  Stream<List<ProjectModel>> watchProjects() {
    return _firestore
        .collection(CollectionNames.projects)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<ProjectModel?> watchProject(String projectId) {
    return _firestore
        .collection(CollectionNames.projects)
        .doc(projectId)
        .snapshots()
        .map(
          (doc) =>
              doc.exists ? ProjectModel.fromMap(doc.data()!, doc.id) : null,
        );
  }

  Stream<List<ProjectMemberModel>> watchProjectMembers(String projectId) {
    return _firestore
        .collection(CollectionNames.projectMembers)
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectMemberModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<MilestoneModel>> watchMilestones(String projectId) {
    return _firestore
        .collection(CollectionNames.milestones)
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MilestoneModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> createWorkspace(WorkspaceModel workspace) {
    return _firestore
        .collection(CollectionNames.workspaces)
        .doc(workspace.workspaceId)
        .set(workspace.toMap());
  }

  Future<void> createCategory(CategoryModel category) {
    return _firestore
        .collection(CollectionNames.categories)
        .doc(category.categoryId)
        .set(category.toMap());
  }

  Future<String> createProject(ProjectModel project) async {
    final ref = _firestore.collection(CollectionNames.projects).doc();
    final value = ProjectModel(
      projectId: ref.id,
      workspaceId: project.workspaceId,
      categoryId: project.categoryId,
      title: project.title,
      description: project.description,
      leadId: project.leadId,
      totalBudget: project.totalBudget,
      spentBudget: 0,
      status: project.status,
      deadline: project.deadline,
      createdAt: project.createdAt,
    );
    await ref.set(value.toMap());
    return ref.id;
  }

  Future<void> updateProject(ProjectModel project) {
    return _firestore
        .collection(CollectionNames.projects)
        .doc(project.projectId)
        .update(project.toMap());
  }

  Future<void> deleteProject(String projectId) {
    return _firestore
        .collection(CollectionNames.projects)
        .doc(projectId)
        .delete();
  }

  Future<void> addProjectMember(ProjectMemberModel member) async {
    final query = await _firestore
        .collection(CollectionNames.projectMembers)
        .where('projectId', isEqualTo: member.projectId)
        .where('userId', isEqualTo: member.userId)
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      throw StateError('Bu kullanıcı proje ekipinde zaten bulunuyor.');
    }
    await _firestore
        .collection(CollectionNames.projectMembers)
        .doc(member.memberDocId)
        .set(member.toMap());
  }

  Future<void> removeProjectMember(String memberDocId) {
    return _firestore
        .collection(CollectionNames.projectMembers)
        .doc(memberDocId)
        .delete();
  }

  Future<void> createMilestone(MilestoneModel milestone) {
    return _firestore
        .collection(CollectionNames.milestones)
        .doc(milestone.milestoneId)
        .set(milestone.toMap());
  }

  Future<void> updateMilestone(MilestoneModel milestone) {
    return _firestore
        .collection(CollectionNames.milestones)
        .doc(milestone.milestoneId)
        .update(milestone.toMap());
  }

  Future<void> deleteMilestone(String milestoneId) {
    return _firestore
        .collection(CollectionNames.milestones)
        .doc(milestoneId)
        .delete();
  }
}
