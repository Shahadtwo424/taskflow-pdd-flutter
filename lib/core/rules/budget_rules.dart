class BudgetRules {
  const BudgetRules._();

  static double calculateCost(double hours, double hourlyRate) =>
      hours * hourlyRate;

  static double calculateSpentBudget(double currentSpent, double cost) =>
      currentSpent + cost;

  static bool crossed80Percent({
    required double previousSpent,
    required double newSpent,
    required double totalBudget,
  }) {
    if (totalBudget <= 0) return false;
    return previousSpent < totalBudget * 0.80 && newSpent >= totalBudget * 0.80;
  }

  static bool reached80Percent({
    required double spentBudget,
    required double totalBudget,
  }) {
    if (totalBudget <= 0) return false;
    return spentBudget >= totalBudget * 0.80;
  }

  static bool canApproveTimeLog({
    required String actorRole,
    required String actorId,
    required String logUserId,
  }) {
    final canApprove = actorRole == 'admin' || actorRole == 'team_lead';
    return canApprove && actorId != logUserId;
  }
}
