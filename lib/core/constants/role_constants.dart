class RoleConstants {
  const RoleConstants._();

  static const admin = 'admin';
  static const teamLead = 'team_lead';
  static const member = 'member';

  static const allRoles = <String>[admin, teamLead, member];

  static bool isValid(String role) => allRoles.contains(role);

  static bool canManageProjects(String role) =>
      role == admin || role == teamLead;

  static bool canApproveTasks(String role) => role == admin || role == teamLead;

  static bool canApproveTimeLogs(String role) =>
      role == admin || role == teamLead;

  static bool canDeleteProjects(String role) => role == admin;
}
