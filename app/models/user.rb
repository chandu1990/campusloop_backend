class User < ApplicationRecord
  include PgSearch::Model

  belongs_to :tenant
  belongs_to :branch, optional: true

  has_secure_password

  has_one_attached :profile_photo

  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes, dependent: :destroy
  has_many :created_events, class_name: "Event", foreign_key: :creator_id, dependent: :destroy
  has_many :event_rsvps, dependent: :destroy
  has_many :events, through: :event_rsvps
  has_many :group_memberships, dependent: :destroy
  has_many :groups, through: :group_memberships
  has_many :chat_participants, dependent: :destroy
  has_many :chats, through: :chat_participants
  has_many :sent_chat_requests, class_name: "ChatRequest", foreign_key: :requester_id, dependent: :destroy
  has_many :received_chat_requests, class_name: "ChatRequest", foreign_key: :recipient_id, dependent: :destroy
  has_many :messages, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :reports, foreign_key: :reporter_id, dependent: :destroy

  enum :role, { student: 0, alumni: 1, faculty: 2, staff: 3, admin: 4 }
  enum :online_status, { offline: 0, online: 1, away: 2 }

  validates :email, presence: true, uniqueness: { scope: :tenant_id }
  validates :first_name, :last_name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }

  before_save :mark_alumni_when_role_is_alumni

  def email_verified?
    email_verified_at.present?
  end

  def pending_password_setup?
    password_setup_required?
  end

  pg_search_scope :search_users,
                  against: [:first_name, :last_name, :email, :current_company, :current_position, :bio],
                  associated_against: { branch: [:name] },
                  using: { tsearch: { prefix: true } }

  scope :for_tenant, ->(tenant) { where(tenant: tenant) }
  scope :active, -> { where(active: true) }
  scope :signup_complete, -> { where(password_setup_required: false).where.not(email_verified_at: nil) }

  def full_name
    "#{first_name} #{last_name}".strip
  end

  def alumnus_of_institution?
    alumni_of_institution? || alumni?
  end

  def mark_alumnus!(batch: batch_year)
    self.alumni_of_institution = true
    self.batch_year = batch if batch.present?
  end

  def graduate!
    raise ActiveRecord::RecordInvalid, self unless student?

    update!(role: :alumni, alumni_of_institution: true)
  end

  def admin_or_staff?
    admin? || staff?
  end

  def who_can_message
    value = contact_preferences.is_a?(Hash) ? contact_preferences["who_can_message"] : nil
    value.presence_in(%w[everyone requests_only nobody]) || "everyone"
  end

  def allows_direct_messages?
    who_can_message == "everyone"
  end

  def requires_chat_request?
    who_can_message == "requests_only"
  end

  def blocks_all_messages?
    who_can_message == "nobody"
  end

  private

  def mark_alumni_when_role_is_alumni
    self.alumni_of_institution = true if alumni?
  end
end
