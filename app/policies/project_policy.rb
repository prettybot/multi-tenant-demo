# Policy for Project authorization
class ProjectPolicy < ApplicationPolicy
  # Scope to ensure organization isolation
  class Scope < ApplicationPolicy::Scope
    def resolve
      # super_admin can see all organizations
      return scope.all if super_admin?

      # return empty if no organization or user
      return scope.none if organization.nil? || user.nil?

      # return empty if user has no membership in the organization
      return scope.none if role.nil?

      # others can only see their organization
      scope.where(organization: organization)
    end
  end

  def show?
    return false unless record

    # super_admin can access everything
    return true if super_admin?

    # Check if guest has access through sharing (can be cross-organization)
    if role == "guest"
      return record.projects_sharers.where(revoked_at: nil).exists?(user_id: user.id)
    end

    # For other roles, must belong to same organization
    return false unless belongs_to_organization?

    case role
    when "org_admin"
      true
    when "manager"
      record.projects_participants.exists?(user_id: user.id)
    else
      false
    end
  end

  def create?
    # super_admin can create in any organization
    return true if super_admin?

    return false unless role

    case role
    when "org_admin", "manager"
      true
    else
      false
    end
  end

  def update?
    return false unless record

    # super_admin can update everything
    return true if super_admin?

    return false unless belongs_to_organization?

    case role
    when "org_admin"
      true
    when "manager"
      record.projects_participants.exists?(user_id: user.id)
    else
      false
    end
  end

  def destroy?
    return false unless record

    # super_admin can delete everything
    return true if super_admin?

    return false unless belongs_to_organization?

    case role
    when "org_admin"
      true
    else
      false
    end
  end

  private

  def belongs_to_organization?
    record.organization_id == organization&.id
  end
end
