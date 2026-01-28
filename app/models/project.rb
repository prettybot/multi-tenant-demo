class Project < ApplicationRecord
  has_many :tasks
  belongs_to :organization
  has_many :projects_participants
  has_many :participants, through: :projects_participants, source: :user
  
  has_many :projects_sharers
  has_many :active_projects_sharers,
           -> { where(revoked_at: nil) },
           class_name: "ProjectsSharer"
  has_many :shared_users, through: :active_projects_sharers, source: :user
  belongs_to :creator, class_name: "User", foreign_key: :creator_id, optional: true
end
