require "test_helper"

class AuthorizationServiceTest < ActiveSupport::TestCase
  def setup
    # Organizations
    @org_a = Organization.create!(name: "Organization A", email: "org_a@example.com")
    @org_b = Organization.create!(name: "Organization B", email: "org_b@example.com")
    
    # Users
    @super_admin = User.create!(
      nickname: "Super Admin",
      email: "super@example.com",
      password_digest: "digest",
      platform_role: "super_admin"
    )
    
    @org_admin_a = User.create!(
      nickname: "Org Admin A",
      email: "admin_a@example.com",
      password_digest: "digest"
    )
    
    @org_admin_b = User.create!(
      nickname: "Org Admin B",
      email: "admin_b@example.com",
      password_digest: "digest"
    )
    
    @manager_a = User.create!(
      nickname: "Manager A",
      email: "manager_a@example.com",
      password_digest: "digest"
    )
    
    @member_a = User.create!(
      nickname: "Member A",
      email: "member_a@example.com",
      password_digest: "digest"
    )
    
    @member_other = User.create!(
      nickname: "Other Member",
      email: "other@example.com",
      password_digest: "digest"
    )
    
    @guest_a = User.create!(
      nickname: "Guest A",
      email: "guest_a@example.com",
      password_digest: "digest"
    )
    
    @guest_b = User.create!(
      nickname: "Guest B",
      email: "guest_b@example.com",
      password_digest: "digest"
    )
    
    @user_without_org = User.create!(
      nickname: "No Org User",
      email: "noorg@example.com",
      password_digest: "digest"
    )
    
    # Memberships
    Membership.create!(user: @org_admin_a, organization: @org_a, role: "org_admin")
    Membership.create!(user: @org_admin_b, organization: @org_b, role: "org_admin")
    Membership.create!(user: @manager_a, organization: @org_a, role: "manager")
    Membership.create!(user: @member_a, organization: @org_a, role: "member")
    Membership.create!(user: @member_other, organization: @org_a, role: "member")
    Membership.create!(user: @guest_a, organization: @org_a, role: "guest")
    Membership.create!(user: @guest_b, organization: @org_b, role: "guest")
    
    # Projects
    @project_a1 = Project.create!(
      organization: @org_a,
      name: "Project A1",
      creator: @org_admin_a
    )
    
    @project_a2 = Project.create!(
      organization: @org_a,
      name: "Project A2",
      creator: @org_admin_a
    )
    
    @project_b1 = Project.create!(
      organization: @org_b,
      name: "Project B1",
      creator: @org_admin_b
    )
    
    # ProjectsParticipants (manager_a participates in project_a1 only)
    ProjectsParticipant.create!(
      organization: @org_a,
      project: @project_a1,
      user: @manager_a
    )
    
    # Tasks
    @task_a1_member = Task.create!(
      organization: @org_a,
      project: @project_a1,
      name: "Task by Member A",
      creator: @member_a
    )
    
    @task_a1_other = Task.create!(
      organization: @org_a,
      project: @project_a1,
      name: "Task by Other",
      creator: @member_other
    )
    
    @task_b1 = Task.create!(
      organization: @org_b,
      project: @project_b1,
      name: "Task in Org B",
      creator: @org_admin_b
    )
    
    # ProjectsSharers
    ProjectsSharer.create!(
      organization: @org_a,
      project: @project_a1,
      user: @guest_b, # Guest from Org B can view project in Org A
      invited_by_user: @org_admin_a,
      revoked_at: nil
    )
    
    ProjectsSharer.create!(
      organization: @org_a,
      project: @project_a2,
      user: @guest_a,
      invited_by_user: @org_admin_a,
      revoked_at: 1.day.ago # Revoked
    )
  end
  
  # ============================================================================
  # 1. Core Functionality Tests
  # ============================================================================
  
  test "TC-1.1.1: authorize! returns true when authorization passes" do
    result = AuthorizationService.authorize!(@org_admin_a, @org_a, @project_a1, :destroy)
    assert_equal true, result
  end
  
  test "TC-1.1.2: authorize! raises Pundit::NotAuthorizedError when authorization fails" do
    assert_raises(Pundit::NotAuthorizedError) do
      AuthorizationService.authorize!(@member_a, @org_a, @project_a1, :destroy)
    end
  end
  
  test "TC-1.1.3: raised error includes query, record, and policy" do
    error = assert_raises(Pundit::NotAuthorizedError) do
      AuthorizationService.authorize!(@member_a, @org_a, @project_a1, :destroy)
    end
    
    assert_equal "destroy?", error.query
    assert_equal @project_a1, error.record
    assert_instance_of ProjectPolicy, error.policy
  end
  
  test "TC-1.2.1: authorized? returns true when authorization passes" do
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a1, :destroy)
  end
  
  test "TC-1.2.2: authorized? returns false when authorization fails (not raise)" do
    assert_not AuthorizationService.authorized?(@member_a, @org_a, @project_a1, :destroy)
  end
  
  test "TC-1.2.3: authorized? works with all action types" do
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a1, :show)
    assert AuthorizationService.authorized?(@manager_a, @org_a, @project_a1, :create)
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a1, :update)
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a1, :destroy)
  end
  
  test "TC-1.3.1: scope_for returns ActiveRecord::Relation" do
    result = AuthorizationService.scope_for(@member_a, @org_a, Project)
    assert_kind_of ActiveRecord::Relation, result
  end
  
  test "TC-1.3.2: scope_for filters records by organization for regular users" do
    scoped_projects = AuthorizationService.scope_for(@org_admin_a, @org_a, Project)
    
    assert_includes scoped_projects, @project_a1
    assert_includes scoped_projects, @project_a2
    assert_not_includes scoped_projects, @project_b1
  end
  
  test "TC-1.3.3: scope_for returns all records for super_admin" do
    scoped_projects = AuthorizationService.scope_for(@super_admin, @org_a, Project)
    
    assert_includes scoped_projects, @project_a1
    assert_includes scoped_projects, @project_a2
    assert_includes scoped_projects, @project_b1
  end
  
  test "TC-1.4.1: build_policy returns correct policy class instance" do
    policy = AuthorizationService.build_policy(@org_admin_a, @org_a, @project_a1)
    
    assert_instance_of ProjectPolicy, policy
    assert_equal @project_a1, policy.record
  end
  
  # ============================================================================
  # 2. Super Admin Tests
  # ============================================================================
  
  test "TC-2.1.1: super_admin can view projects in any organization" do
    assert AuthorizationService.authorized?(@super_admin, @org_a, @project_a1, :show)
    assert AuthorizationService.authorized?(@super_admin, @org_b, @project_b1, :show)
  end
  
  test "TC-2.1.3: super_admin can update projects in any organization" do
    assert AuthorizationService.authorized?(@super_admin, @org_a, @project_a1, :update)
    assert AuthorizationService.authorized?(@super_admin, @org_b, @project_b1, :update)
  end
  
  test "TC-2.1.4: super_admin can destroy projects in any organization" do
    assert AuthorizationService.authorized?(@super_admin, @org_a, @project_a1, :destroy)
    assert AuthorizationService.authorized?(@super_admin, @org_b, @project_b1, :destroy)
  end
  
  test "TC-2.1.7: super_admin can update tasks in any organization" do
    assert AuthorizationService.authorized?(@super_admin, @org_a, @task_a1_member, :update)
    assert AuthorizationService.authorized?(@super_admin, @org_b, @task_b1, :update)
  end
  
  test "TC-2.1.9: super_admin's scope_for returns all records across organizations" do
    scoped_projects = AuthorizationService.scope_for(@super_admin, @org_a, Project)
    
    assert_equal 3, scoped_projects.count
    assert_includes scoped_projects, @project_a1
    assert_includes scoped_projects, @project_b1
  end
  
  # ============================================================================
  # 3. Org Admin Tests
  # ============================================================================
  
  test "TC-2.2.1: org_admin can view all projects in their organization" do
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a1, :show)
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a2, :show)
  end
  
  test "TC-2.2.2: org_admin can create projects in their organization" do
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a1, :create)
  end
  
  test "TC-2.2.4: org_admin can destroy all projects in their organization" do
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a1, :destroy)
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @project_a2, :destroy)
  end
  
  test "TC-2.2.7: org_admin can update all tasks in their organization" do
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @task_a1_member, :update)
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, @task_a1_other, :update)
  end
  
  test "TC-2.2.9: org_admin cannot access projects in other organizations" do
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_a, @project_b1, :show)
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_a, @project_b1, :update)
  end
  
  test "TC-2.2.10: org_admin cannot access tasks in other organizations" do
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_a, @task_b1, :show)
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_a, @task_b1, :update)
  end
  
  # ============================================================================
  # 4. Manager Tests
  # ============================================================================
  
  test "TC-2.3.1: manager can view projects they participate in" do
    assert AuthorizationService.authorized?(@manager_a, @org_a, @project_a1, :show)
  end
  
  test "TC-2.3.2: manager cannot view projects they don't participate in" do
    assert_not AuthorizationService.authorized?(@manager_a, @org_a, @project_a2, :show)
  end
  
  test "TC-2.3.3: manager can create projects in their organization" do
    assert AuthorizationService.authorized?(@manager_a, @org_a, @project_a1, :create)
  end
  
  test "TC-2.3.4: manager can update projects they participate in" do
    assert AuthorizationService.authorized?(@manager_a, @org_a, @project_a1, :update)
  end
  
  test "TC-2.3.5: manager cannot update projects they don't participate in" do
    assert_not AuthorizationService.authorized?(@manager_a, @org_a, @project_a2, :update)
  end
  
  test "TC-2.3.6: manager cannot destroy projects" do
    assert_not AuthorizationService.authorized?(@manager_a, @org_a, @project_a1, :destroy)
  end
  
  test "TC-2.3.7: manager can view tasks in projects they participate in" do
    assert AuthorizationService.authorized?(@manager_a, @org_a, @task_a1_member, :show)
  end
  
  test "TC-2.3.10: manager can update tasks in projects they participate in" do
    assert AuthorizationService.authorized?(@manager_a, @org_a, @task_a1_member, :update)
    assert AuthorizationService.authorized?(@manager_a, @org_a, @task_a1_other, :update)
  end
  
  test "TC-2.3.12: manager can destroy tasks in projects they participate in" do
    assert AuthorizationService.authorized?(@manager_a, @org_a, @task_a1_member, :destroy)
  end
  
  # ============================================================================
  # 5. Member Tests
  # ============================================================================
  
  test "TC-2.4.3: member can view only tasks they created" do
    assert AuthorizationService.authorized?(@member_a, @org_a, @task_a1_member, :show)
  end
  
  test "TC-2.4.4: member cannot view tasks created by others" do
    assert_not AuthorizationService.authorized?(@member_a, @org_a, @task_a1_other, :show)
  end
  
  test "TC-2.4.5: member can update only tasks they created" do
    assert AuthorizationService.authorized?(@member_a, @org_a, @task_a1_member, :update)
  end
  
  test "TC-2.4.6: member cannot update tasks created by others" do
    assert_not AuthorizationService.authorized?(@member_a, @org_a, @task_a1_other, :update)
  end
  
  test "TC-2.4.7: member cannot destroy tasks" do
    assert_not AuthorizationService.authorized?(@member_a, @org_a, @task_a1_member, :destroy)
  end
  
  test "TC-2.4.8: member cannot create projects" do
    assert_not AuthorizationService.authorized?(@member_a, @org_a, @project_a1, :create)
  end
  
  # ============================================================================
  # 6. Guest Tests
  # ============================================================================
  
  test "TC-2.5.1: guest can view projects that are shared with them (not revoked)" do
    # guest_b from Org B can view shared project in Org A
    assert AuthorizationService.authorized?(@guest_b, @org_b, @project_a1, :show)
  end
  
  test "TC-2.5.3: guest cannot view projects where sharing is revoked" do
    assert_not AuthorizationService.authorized?(@guest_a, @org_a, @project_a2, :show)
  end
  
  test "TC-2.5.4: guest cannot create projects" do
    assert_not AuthorizationService.authorized?(@guest_a, @org_a, @project_a1, :create)
  end
  
  test "TC-2.5.5: guest cannot update projects" do
    assert_not AuthorizationService.authorized?(@guest_b, @org_b, @project_a1, :update)
  end
  
  test "TC-2.5.6: guest cannot destroy projects" do
    assert_not AuthorizationService.authorized?(@guest_b, @org_b, @project_a1, :destroy)
  end
  
  test "TC-2.5.7: guest cannot view tasks" do
    assert_not AuthorizationService.authorized?(@guest_a, @org_a, @task_a1_member, :show)
  end
  
  # ============================================================================
  # 7. No Membership Tests
  # ============================================================================
  
  test "TC-2.6.1: user without membership cannot view projects" do
    assert_not AuthorizationService.authorized?(@user_without_org, @org_a, @project_a1, :show)
  end
  
  test "TC-2.6.2: user without membership cannot create projects" do
    assert_not AuthorizationService.authorized?(@user_without_org, @org_a, @project_a1, :create)
  end
  
  test "TC-2.6.5: user without membership cannot view tasks" do
    assert_not AuthorizationService.authorized?(@user_without_org, @org_a, @task_a1_member, :show)
  end
  
  test "TC-2.6.9: scope_for returns empty relation for user without membership" do
    scoped_projects = AuthorizationService.scope_for(@user_without_org, @org_a, Project)
    assert_equal 0, scoped_projects.count
  end
  
  # ============================================================================
  # 8. Cross-Organization Isolation Tests
  # ============================================================================
  
  test "TC-3.1.1: org_admin in Org A cannot view projects in Org B" do
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_a, @project_b1, :show)
  end
  
  test "TC-3.1.2: org_admin in Org A cannot update projects in Org B" do
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_a, @project_b1, :update)
  end
  
  test "TC-3.1.4: manager in Org A cannot view tasks in Org B" do
    assert_not AuthorizationService.authorized?(@manager_a, @org_a, @task_b1, :show)
  end
  
  test "TC-3.1.7: scope_for only returns resources from user's organization" do
    scoped_projects = AuthorizationService.scope_for(@org_admin_a, @org_a, Project)
    
    assert_equal 2, scoped_projects.count
    assert_includes scoped_projects, @project_a1
    assert_includes scoped_projects, @project_a2
    assert_not_includes scoped_projects, @project_b1
  end
  
  test "TC-3.2.1: user in Org A cannot access Project with same ID in Org B" do
    # Even if project IDs could theoretically overlap, organization check prevents access
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_a, @project_b1, :show)
  end
  
  # ============================================================================
  # 9. Edge Cases
  # ============================================================================
  
  test "TC-4.1.4: returns false when user is nil (authorized?)" do
    assert_not AuthorizationService.authorized?(nil, @org_a, @project_a1, :show)
  end
  
  test "TC-4.1.5: returns empty relation when user is nil (scope_for)" do
    scoped_projects = AuthorizationService.scope_for(nil, @org_a, Project)
    assert_equal 0, scoped_projects.count
  end
  
  test "TC-4.3.2: returns false for all actions when user not in organization" do
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_b, @project_b1, :show)
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_b, @project_b1, :create)
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_b, @project_b1, :update)
    assert_not AuthorizationService.authorized?(@org_admin_a, @org_b, @project_b1, :destroy)
  end
  
  # ============================================================================
  # 10. Integration Tests
  # ============================================================================
  
  test "TC-5.1.1: manager can access project after being added as participant" do
    # Initially manager_a cannot access project_a2
    assert_not AuthorizationService.authorized?(@manager_a, @org_a, @project_a2, :show)
    
    # Add as participant
    ProjectsParticipant.create!(
      organization: @org_a,
      project: @project_a2,
      user: @manager_a
    )
    
    # Now can access
    assert AuthorizationService.authorized?(@manager_a, @org_a, @project_a2, :show)
  end
  
  test "TC-5.1.2: manager loses access after being removed as participant" do
    # Initially can access
    assert AuthorizationService.authorized?(@manager_a, @org_a, @project_a1, :show)
    
    # Remove participation
    ProjectsParticipant.where(project: @project_a1, user: @manager_a).destroy_all
    
    # No longer has access
    assert_not AuthorizationService.authorized?(@manager_a, @org_a, @project_a1, :show)
  end
  
  test "TC-6.1.2: guest loses access after sharing is revoked" do
    # guest_b can initially access
    assert AuthorizationService.authorized?(@guest_b, @org_b, @project_a1, :show)
    
    # Revoke sharing
    ProjectsSharer.where(project: @project_a1, user: @guest_b).update_all(revoked_at: Time.current)
    
    # No longer has access
    assert_not AuthorizationService.authorized?(@guest_b, @org_b, @project_a1, :show)
  end
  
  # ============================================================================
  # 11. Composite Scenarios
  # ============================================================================
  
  test "TC-7.3.1: complete workflow - admin creates, manager participates, member creates task" do
    # org_admin creates project
    new_project = Project.create!(
      organization: @org_a,
      name: "Workflow Project",
      creator: @org_admin_a
    )
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, new_project, :show)
    
    # manager participates
    ProjectsParticipant.create!(
      organization: @org_a,
      project: new_project,
      user: @manager_a
    )
    assert AuthorizationService.authorized?(@manager_a, @org_a, new_project, :show)
    
    # member creates task
    new_task = Task.create!(
      organization: @org_a,
      project: new_project,
      name: "Workflow Task",
      creator: @member_a
    )
    
    # member can view their own task
    assert AuthorizationService.authorized?(@member_a, @org_a, new_task, :show)
    
    # manager can view task in participated project
    assert AuthorizationService.authorized?(@manager_a, @org_a, new_task, :show)
    
    # org_admin can view all tasks
    assert AuthorizationService.authorized?(@org_admin_a, @org_a, new_task, :show)
  end
  
  test "TC-7.4.3: manager can update tasks created by members in participated projects" do
    # task_a1_member was created by member_a
    # manager_a participates in project_a1
    assert AuthorizationService.authorized?(@manager_a, @org_a, @task_a1_member, :update)
  end
  
  # ============================================================================
  # 12. Scope Chaining Tests
  # ============================================================================
  
  test "TC-8.1.2: scope_for result is chainable with additional queries" do
    scoped_projects = AuthorizationService.scope_for(@org_admin_a, @org_a, Project)
    
    # Can chain additional queries
    filtered_projects = scoped_projects.where(name: "Project A1")
    assert_equal 1, filtered_projects.count
    assert_equal @project_a1, filtered_projects.first
  end
end
