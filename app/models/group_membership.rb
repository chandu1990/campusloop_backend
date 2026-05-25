class GroupMembership < ApplicationRecord
  belongs_to :group
  belongs_to :user

  enum :role, { member: 0, moderator: 1, admin: 2 }

  validates :user_id, uniqueness: { scope: :group_id }
end
