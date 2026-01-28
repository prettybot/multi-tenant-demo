class Task < ApplicationRecord
  belongs_to :project
  belongs_to :organization
  belongs_to :creator, class_name: "User", foreign_key: :creator_id, optional: true
end
