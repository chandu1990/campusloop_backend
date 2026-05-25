class Branch < ApplicationRecord
  include TenantScoped

  has_many :users, dependent: :nullify
  has_many :posts, dependent: :destroy
  has_many :events, dependent: :destroy
  has_many :groups, dependent: :destroy

  validates :name, :slug, presence: true
  validates :slug, uniqueness: { scope: :tenant_id }

  scope :active, -> { where(active: true) }
end
