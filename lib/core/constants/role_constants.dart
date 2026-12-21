class RoleConstants {
  const RoleConstants._();

  static const admin = 'admin';
  static const teamLead = 'team_lead';
  static const member = 'member';

  static const allRoles = <String>[admin, teamLead, member];

  static bool isValid(String role) => allRoles.contains(role);
}
