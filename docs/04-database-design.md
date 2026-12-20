# 04 - Veritabanı Tasarımı (Database Design)

## 1. Genel Yaklaşım
**TaskFlow** uygulaması, gerçek zamanlı ve ölçeklenebilir bir NoSQL veritabanı olan **Cloud Firestore** kullanır. Veritabanı, en az **15 ilişkisel koleksiyon** (document references / ID tabanlı ilişkiler) içerecek şekilde tasarlanmıştır.

## 2. Firestore Koleksiyonları (15 Koleksiyon)

### 1. `users`
- `uid` (string, PK) - Firebase Auth UID
- `fullName` (string)
- `email` (string)
- `role` (string) - `admin` | `team_lead` | `member`
- `hourlyRate` (number) - Otomatik bütçe hesaplaması için saatlik ücret
- `isActive` (boolean)
- `createdAt` (timestamp)

### 2. `workspaces`
- `workspaceId` (string, PK)
- `name` (string)
- `description` (string)
- `createdBy` (string, FK → `users.uid`)
- `createdAt` (timestamp)

### 3. `categories`
- `categoryId` (string, PK)
- `workspaceId` (string, FK → `workspaces.workspaceId`)
- `name` (string)
- `colorCode` (string)

### 4. `projects`
- `projectId` (string, PK)
- `workspaceId` (string, FK → `workspaces.workspaceId`)
- `categoryId` (string, FK → `categories.categoryId`)
- `title` (string)
- `description` (string)
- `leadId` (string, FK → `users.uid`)
- `totalBudget` (number)
- `spentBudget` (number)
- `status` (string) - `active` | `completed` | `on_hold`
- `deadline` (timestamp)
- `createdAt` (timestamp)

### 5. `project_members`
- `memberDocId` (string, PK)
- `projectId` (string, FK → `projects.projectId`)
- `userId` (string, FK → `users.uid`)
- `projectRole` (string) - `lead` | `member`
- `joinedAt` (timestamp)

### 6. `milestones`
- `milestoneId` (string, PK)
- `projectId` (string, FK → `projects.projectId`)
- `title` (string)
- `dueDate` (timestamp)
- `status` (string) - `pending` | `completed`

### 7. `tasks`
- `taskId` (string, PK)
- `projectId` (string, FK → `projects.projectId`)
- `milestoneId` (string, FK → `milestones.milestoneId`, nullable)
- `assignedTo` (string, FK → `users.uid`)
- `title` (string)
- `description` (string)
- `priority` (string) - `low` | `medium` | `high`
- `status` (string) - `pending` | `in_progress` | `under_review` | `approved` | `rejected`
- `rejectionReason` (string, nullable)
- `dueDate` (timestamp)
- `createdAt` (timestamp)

### 8. `subtasks`
- `subtaskId` (string, PK)
- `taskId` (string, FK → `tasks.taskId`)
- `title` (string)
- `isCompleted` (boolean)
- `createdAt` (timestamp)

### 9. `task_dependencies`
- `dependencyId` (string, PK)
- `taskId` (string, FK → `tasks.taskId`) - Bağımlı görev
- `dependsOnTaskId` (string, FK → `tasks.taskId`) - Ön koşul görev
- `createdAt` (timestamp)

### 10. `task_comments`
- `commentId` (string, PK)
- `taskId` (string, FK → `tasks.taskId`)
- `userId` (string, FK → `users.uid`)
- `content` (string)
- `createdAt` (timestamp)

### 11. `time_logs`
- `logId` (string, PK)
- `taskId` (string, FK → `tasks.taskId`)
- `projectId` (string, FK → `projects.projectId`)
- `userId` (string, FK → `users.uid`)
- `hours` (number)
- `calculatedCost` (number) - `hours × users.hourlyRate`
- `approvalStatus` (string) - `pending` | `approved` | `rejected`
- `loggedAt` (timestamp)

### 12. `invoices`
- `invoiceId` (string, PK)
- `projectId` (string, FK → `projects.projectId`)
- `amount` (number)
- `status` (string) - `draft` | `issued` | `paid`
- `issuedAt` (timestamp)

### 13. `notifications`
- `notificationId` (string, PK)
- `userId` (string, FK → `users.uid`)
- `title` (string)
- `message` (string)
- `type` (string) - `task_assigned` | `task_status` | `budget_alert`
- `isRead` (boolean)
- `createdAt` (timestamp)

### 14. `support_tickets`
- `ticketId` (string, PK)
- `userId` (string, FK → `users.uid`)
- `subject` (string)
- `message` (string)
- `status` (string) - `open` | `in_progress` | `closed`
- `createdAt` (timestamp)

### 15. `activity_logs`
- `activityId` (string, PK)
- `userId` (string, FK → `users.uid`)
- `action` (string) - Örn: `TASK_APPROVED`, `ROLE_CHANGED`, `TIME_LOG_APPROVED`
- `targetCollection` (string)
- `targetId` (string)
- `timestamp` (timestamp)