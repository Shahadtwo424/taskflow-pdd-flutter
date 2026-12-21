import 'package:flutter/foundation.dart';

import '../core/utils/error_handler.dart';
import '../models/category_model.dart';
import '../models/milestone_model.dart';
import '../models/project_member_model.dart';
import '../models/project_model.dart';
import '../models/workspace_model.dart';
import '../repositories/project_repository.dart';

class ProjectProvider extends ChangeNotifier {
  ProjectProvider({ProjectRepository? repository})
    : _repository = repository ?? ProjectRepository();

  final ProjectRepository _repository;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _statusFilter = 'all';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get statusFilter => _statusFilter;

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setStatusFilter(String value) {
    _statusFilter = value;
    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }

  List<ProjectModel> filterProjects(List<ProjectModel> projects) {
    var result = projects;
    if (_statusFilter != 'all') {
      result = result.where((item) => item.status == _statusFilter).toList();
    }
    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result
          .where(
            (item) =>
                item.title.toLowerCase().contains(query) ||
                item.description.toLowerCase().contains(query),
          )
          .toList();
    }
    return result;
  }

  Stream<List<WorkspaceModel>> watchWorkspaces() =>
      _repository.watchWorkspaces();
  Stream<List<CategoryModel>> watchCategories(String? workspaceId) =>
      _repository.watchCategories(workspaceId);
  Stream<List<ProjectModel>> watchProjects() => _repository.watchProjects();
  Stream<ProjectModel?> watchProject(String projectId) =>
      _repository.watchProject(projectId);
  Stream<List<ProjectMemberModel>> watchProjectMembers(String projectId) =>
      _repository.watchProjectMembers(projectId);
  Stream<List<MilestoneModel>> watchMilestones(String projectId) =>
      _repository.watchMilestones(projectId);

  Future<bool> createWorkspace(WorkspaceModel value) =>
      _run(() => _repository.createWorkspace(value));
  Future<bool> createCategory(CategoryModel value) =>
      _run(() => _repository.createCategory(value));
  Future<bool> createProject(ProjectModel value) => _run(() async {
    await _repository.createProject(value);
  });
  Future<bool> updateProject(ProjectModel value) =>
      _run(() => _repository.updateProject(value));
  Future<bool> deleteProject(String projectId) =>
      _run(() => _repository.deleteProject(projectId));
  Future<bool> addProjectMember(ProjectMemberModel value) =>
      _run(() => _repository.addProjectMember(value));
  Future<bool> removeProjectMember(String memberDocId) =>
      _run(() => _repository.removeProjectMember(memberDocId));
  Future<bool> createMilestone(MilestoneModel value) =>
      _run(() => _repository.createMilestone(value));
  Future<bool> updateMilestone(MilestoneModel value) =>
      _run(() => _repository.updateMilestone(value));
  Future<bool> deleteMilestone(String milestoneId) =>
      _run(() => _repository.deleteMilestone(milestoneId));

  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (error) {
      _errorMessage = ErrorHandler.from(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
