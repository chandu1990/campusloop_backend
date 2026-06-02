class Event < ApplicationRecord
  include TenantScoped

  belongs_to :branch, optional: true
  belongs_to :creator, class_name: "User"

  has_many :event_rsvps, dependent: :destroy
  has_many :attendees, through: :event_rsvps, source: :user
  has_one_attached :banner

  enum :status, { draft: 0, published: 1, cancelled: 2 }
  enum :event_type, {
    general: 0, alumni_meet: 1, annual_day: 2, hackathon: 3,
    faculty: 4, webinar: 5, sports: 6, other: 7
  }

  validates :title, :starts_at, presence: true

  scope :upcoming, -> { where("starts_at >= ?", Time.current).order(starts_at: :asc) }
  scope :past, -> { where("starts_at < ?", Time.current).order(starts_at: :desc) }
  scope :published_events, -> { where(status: :published) }

  def past?
    starts_at < Time.current
  end
end
