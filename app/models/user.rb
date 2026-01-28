class User < ApplicationRecord
  has_many :memberships
  has_many :organizations, through: :memberships
  has_many :audit_logs
  has_many :projects
  has_many :tasks

  def role_in_org(organization)
    memberships.find_by(organization_id: organization.id)&.role
  end
end
