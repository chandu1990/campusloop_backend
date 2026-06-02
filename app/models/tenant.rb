class Tenant < ApplicationRecord
  has_many :branches, dependent: :destroy
  has_many :users, dependent: :destroy
  has_many :posts, dependent: :destroy
  has_many :events, dependent: :destroy
  has_many :groups, dependent: :destroy
  has_many :chats, dependent: :destroy
  has_many :chat_requests, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :reports, dependent: :destroy

  validates :name, :slug, :app_name, presence: true
  validates :slug, uniqueness: true, format: { with: /\A[a-z0-9\-]+\z/ }

  scope :active, -> { where(active: true) }

  def branding
    {
      app_name: app_name,
      logo_url: logo_url,
      primary_color: primary_color,
      secondary_color: secondary_color,
      accent_color: accent_color,
      homepage_background_url: homepage_background_url,
      institution_details: institution_details
    }
  end
end
