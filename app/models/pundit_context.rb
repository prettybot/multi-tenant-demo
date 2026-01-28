# Pundit context object to pass both user and organization
class PunditContext
  attr_reader :user, :organization

  def initialize(user, organization)
    @user = user
    @organization = organization
  end

  # Organization-level role (org_admin, manager, member, guest)
  def role
    @role ||= user&.role_in_org(organization)
  end

  # Platform-level role (super_admin, user)
  def platform_role
    @platform_role ||= user&.platform_role
  end

  def super_admin?
    platform_role == "super_admin"
  end
end
