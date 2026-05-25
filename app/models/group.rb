class Group < ApplicationRecord
  include TenantScoped

  belongs_to :branch, optional: true
  has_many :group_memberships, dependent: :destroy
  has_many :members, through: :group_memberships, source: :user
  has_one :chat, dependent: :destroy

  enum :group_type, { custom: 0, branch: 1, batch: 2 }

  validates :name, presence: true
end
