class ProjectsSharer < ApplicationRecord
  belongs_to :organization
  belongs_to :project
  belongs_to :user
  belongs_to :invited_by_user, class_name: "User"

  after_commit :ensure_guest_membership, on: [ :create, :update ]

  private

  def ensure_guest_membership
    return unless revoked_at.nil?

    membership = Membership.find_or_initialize_by(
      user_id: user_id,
      organization_id: project.organization_id
    )
    membership.role ||= "guest"
    membership.save! if membership.changed?
  end
end
