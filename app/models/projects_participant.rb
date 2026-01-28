class ProjectsParticipant < ApplicationRecord
  belongs_to :organization
  belongs_to :project
  belongs_to :user
end
