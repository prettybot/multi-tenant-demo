# AuthorizationService Test Cases

## Test Coverage Categories

### 1. Core Functionality Tests

#### 1.1 `authorize!` method
- **TC-1.1.1**: Should return true when authorization passes
- **TC-1.1.2**: Should raise Pundit::NotAuthorizedError when authorization fails
- **TC-1.1.3**: Should include query, record, and policy in the raised error
- **TC-1.1.4**: Should work with Project records
- **TC-1.1.5**: Should work with Task records

#### 1.2 `authorized?` method
- **TC-1.2.1**: Should return true when authorization passes
- **TC-1.2.2**: Should return false when authorization fails (not raise error)
- **TC-1.2.3**: Should work with all action types (show, create, update, destroy)

#### 1.3 `scope_for` method
- **TC-1.3.1**: Should return ActiveRecord::Relation
- **TC-1.3.2**: Should filter records by organization for regular users
- **TC-1.3.3**: Should return all records for super_admin
- **TC-1.3.4**: Should return empty relation when user has no access
- **TC-1.3.5**: Should work with Project class
- **TC-1.3.6**: Should work with Task class

#### 1.4 `build_policy` method
- **TC-1.4.1**: Should return correct policy class instance (ProjectPolicy)
- **TC-1.4.2**: Should return correct policy class instance (TaskPolicy)
- **TC-1.4.3**: Should build PunditContext with user and organization
- **TC-1.4.4**: Should work with class instead of instance

---

### 2. Role-Based Access Control (RBAC) Tests

#### 2.1 super_admin role
- **TC-2.1.1**: super_admin can view projects in any organization
- **TC-2.1.2**: super_admin can create projects in any organization
- **TC-2.1.3**: super_admin can update projects in any organization
- **TC-2.1.4**: super_admin can destroy projects in any organization
- **TC-2.1.5**: super_admin can view tasks in any organization
- **TC-2.1.6**: super_admin can create tasks in any organization
- **TC-2.1.7**: super_admin can update tasks in any organization
- **TC-2.1.8**: super_admin can destroy tasks in any organization
- **TC-2.1.9**: super_admin's scope_for returns all records across organizations

#### 2.2 org_admin role
- **TC-2.2.1**: org_admin can view all projects in their organization
- **TC-2.2.2**: org_admin can create projects in their organization
- **TC-2.2.3**: org_admin can update all projects in their organization
- **TC-2.2.4**: org_admin can destroy all projects in their organization
- **TC-2.2.5**: org_admin can view all tasks in their organization
- **TC-2.2.6**: org_admin can create tasks in their organization
- **TC-2.2.7**: org_admin can update all tasks in their organization
- **TC-2.2.8**: org_admin can destroy all tasks in their organization
- **TC-2.2.9**: org_admin cannot access projects in other organizations
- **TC-2.2.10**: org_admin cannot access tasks in other organizations

#### 2.3 manager role
- **TC-2.3.1**: manager can view projects they participate in
- **TC-2.3.2**: manager cannot view projects they don't participate in
- **TC-2.3.3**: manager can create projects in their organization
- **TC-2.3.4**: manager can update projects they participate in
- **TC-2.3.5**: manager cannot update projects they don't participate in
- **TC-2.3.6**: manager cannot destroy projects
- **TC-2.3.7**: manager can view tasks in projects they participate in
- **TC-2.3.8**: manager cannot view tasks in projects they don't participate in
- **TC-2.3.9**: manager can create tasks in their organization
- **TC-2.3.10**: manager can update tasks in projects they participate in
- **TC-2.3.11**: manager cannot update tasks in projects they don't participate in
- **TC-2.3.12**: manager can destroy tasks in projects they participate in
- **TC-2.3.13**: manager cannot destroy tasks in projects they don't participate in

#### 2.4 member role
- **TC-2.4.1**: member cannot view projects they don't participate in
- **TC-2.4.2**: member can create tasks in their organization
- **TC-2.4.3**: member can view only tasks they created
- **TC-2.4.4**: member cannot view tasks created by others
- **TC-2.4.5**: member can update only tasks they created
- **TC-2.4.6**: member cannot update tasks created by others
- **TC-2.4.7**: member cannot destroy tasks
- **TC-2.4.8**: member cannot create projects
- **TC-2.4.9**: member cannot update projects
- **TC-2.4.10**: member cannot destroy projects

#### 2.5 guest role
- **TC-2.5.1**: guest can view projects that are shared with them (not revoked)
- **TC-2.5.2**: guest cannot view projects that are not shared with them
- **TC-2.5.3**: guest cannot view projects where sharing is revoked
- **TC-2.5.4**: guest cannot create projects
- **TC-2.5.5**: guest cannot update projects
- **TC-2.5.6**: guest cannot destroy projects
- **TC-2.5.7**: guest cannot view tasks
- **TC-2.5.8**: guest cannot create tasks
- **TC-2.5.9**: guest cannot update tasks
- **TC-2.5.10**: guest cannot destroy tasks

#### 2.6 no membership (nil role)
- **TC-2.6.1**: user without membership cannot view projects
- **TC-2.6.2**: user without membership cannot create projects
- **TC-2.6.3**: user without membership cannot update projects
- **TC-2.6.4**: user without membership cannot destroy projects
- **TC-2.6.5**: user without membership cannot view tasks
- **TC-2.6.6**: user without membership cannot create tasks
- **TC-2.6.7**: user without membership cannot update tasks
- **TC-2.6.8**: user without membership cannot destroy tasks
- **TC-2.6.9**: scope_for returns empty relation for user without membership

---

### 3. Organization Isolation Tests (Multi-Tenancy)

#### 3.1 Cross-organization access prevention
- **TC-3.1.1**: org_admin in Org A cannot view projects in Org B
- **TC-3.1.2**: org_admin in Org A cannot update projects in Org B
- **TC-3.1.3**: org_admin in Org A cannot destroy projects in Org B
- **TC-3.1.4**: manager in Org A cannot view tasks in Org B
- **TC-3.1.5**: manager in Org A cannot update tasks in Org B
- **TC-3.1.6**: member in Org A cannot view tasks created by member in Org B
- **TC-3.1.7**: scope_for only returns resources from user's organization

#### 3.2 Same resource ID in different organizations
- **TC-3.2.1**: user in Org A cannot access Project with same ID that exists in Org B
- **TC-3.2.2**: user in Org A cannot access Task with same ID that exists in Org B

---

### 4. Edge Cases and Error Handling

#### 4.1 Nil/missing values
- **TC-4.1.1**: Should handle nil user gracefully
- **TC-4.1.2**: Should handle nil organization gracefully
- **TC-4.1.3**: Should handle nil record gracefully
- **TC-4.1.4**: Should return false when user is nil (authorized?)
- **TC-4.1.5**: Should return empty relation when user is nil (scope_for)

#### 4.2 Invalid inputs
- **TC-4.2.1**: Should raise error for invalid action name
- **TC-4.2.2**: Should raise error for non-existent policy class
- **TC-4.2.3**: Should handle record with missing organization_id

#### 4.3 User without organization membership
- **TC-4.3.1**: User exists but has no membership in the given organization
- **TC-4.3.2**: Should return false for all actions when user not in organization
- **TC-4.3.3**: scope_for should return empty relation

---

### 5. Integration with ProjectsParticipants

#### 5.1 Manager participation
- **TC-5.1.1**: manager can access project after being added as participant
- **TC-5.1.2**: manager loses access to project after being removed as participant
- **TC-5.1.3**: manager can access tasks in participated projects
- **TC-5.1.4**: manager cannot access tasks in non-participated projects

---

### 6. Integration with ProjectsSharers

#### 6.1 Guest sharing
- **TC-6.1.1**: guest can view project after sharing is created
- **TC-6.1.2**: guest loses access after sharing is revoked (revoked_at set)
- **TC-6.1.3**: guest from different organization can view shared project
- **TC-6.1.4**: multiple guests can access the same shared project

---

### 7. Composite Scenarios (Real-world use cases)

#### 7.1 Role changes
- **TC-7.1.1**: user promoted from member to manager gains appropriate access
- **TC-7.1.2**: user demoted from manager to member loses appropriate access
- **TC-7.1.3**: user promoted to org_admin gains full access to organization

#### 7.2 Multiple organizations
- **TC-7.2.1**: user in multiple organizations can access resources in both
- **TC-7.2.2**: user's permissions are correctly scoped to each organization
- **TC-7.2.3**: super_admin can access resources across all organizations user belongs to

#### 7.3 Project lifecycle
- **TC-7.3.1**: org_admin creates project, manager participates, member creates task
- **TC-7.3.2**: manager can update task in participated project
- **TC-7.3.3**: org_admin can destroy project (cascades to tasks)

#### 7.4 Task ownership
- **TC-7.4.1**: member creates task and can update it
- **TC-7.4.2**: same member cannot update task created by another member
- **TC-7.4.3**: manager can update tasks created by members in participated projects
- **TC-7.4.4**: org_admin can update all tasks in organization

---

### 8. Performance and Scope Tests

#### 8.1 Scope filtering efficiency
- **TC-8.1.1**: scope_for uses WHERE clauses (not in-memory filtering)
- **TC-8.1.2**: scope_for result is chainable with additional queries
- **TC-8.1.3**: scope_for with multiple resources in different organizations

#### 8.2 Batch operations
- **TC-8.2.1**: authorized? can be called multiple times with different records
- **TC-8.2.2**: scope_for can be used for bulk authorization checks

---

### 9. Compatibility Tests

#### 9.1 Service usage patterns
- **TC-9.1.1**: Can be called from background jobs
- **TC-9.1.2**: Can be called from service objects
- **TC-9.1.3**: Does not depend on controller context
- **TC-9.1.4**: Thread-safe (no shared state)

---

## Test Data Requirements

For comprehensive testing, we need:

1. **Organizations**: 
   - Org A, Org B (for isolation tests)

2. **Users**:
   - super_admin (platform_role: 'super_admin')
   - org_admin_a (member of Org A with role 'org_admin')
   - org_admin_b (member of Org B with role 'org_admin')
   - manager_a (member of Org A with role 'manager')
   - manager_b (member of Org B with role 'manager')
   - member_a (member of Org A with role 'member')
   - member_b (member of Org B with role 'member')
   - guest_a (member of Org A with role 'guest')
   - guest_b (member of Org B with role 'guest')
   - user_without_org (no memberships)

3. **Projects**:
   - project_a1 (in Org A, with manager_a as participant)
   - project_a2 (in Org A, without manager_a as participant)
   - project_b1 (in Org B, with manager_b as participant)
   - shared_project (in Org A, shared with guest_b from Org B)

4. **Tasks**:
   - task_a1_member (in project_a1, created by member_a)
   - task_a1_other (in project_a1, created by other member)
   - task_b1 (in project_b1, created by member_b)

5. **ProjectsParticipants**:
   - manager_a participates in project_a1

6. **ProjectsSharers**:
   - project_a1 shared with guest_b (revoked_at: nil)
   - project_a2 shared with guest_a (revoked_at: 1 day ago)

---

## Priority Levels

- **P0 (Critical)**: TC-1.*, TC-2.1.*, TC-2.2.*, TC-3.1.* - Core functionality and basic RBAC
- **P1 (High)**: TC-2.3.*, TC-2.4.*, TC-2.5.*, TC-5.*, TC-6.* - Advanced RBAC and integrations
- **P2 (Medium)**: TC-4.*, TC-7.* - Edge cases and composite scenarios
- **P3 (Low)**: TC-8.*, TC-9.* - Performance and compatibility

---

## Estimated Test Count

- Core Functionality: 14 tests
- RBAC (all roles): 49 tests
- Organization Isolation: 7 tests
- Edge Cases: 10 tests
- Integrations: 6 tests
- Composite Scenarios: 8 tests
- Performance: 3 tests
- Compatibility: 4 tests

**Total: ~101 test cases**

For practical implementation, focus on P0 and P1 tests (~65 tests) which cover the critical authorization paths.
