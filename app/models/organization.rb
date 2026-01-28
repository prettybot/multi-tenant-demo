class Organization < ApplicationRecord
  has_many :projects
  has_many :tasks
  has_many :projects_sharers
  has_many :projects_participants
  has_many :memberships
  has_many :users, through: :memberships
  has_many :audit_logs
end
