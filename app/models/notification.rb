class Notification < ApplicationRecord
  include TenantScoped

  belongs_to :user
  belongs_to :notifiable, polymorphic: true, optional: true

  enum :notification_type, {
    message: 0, like: 1, comment: 2, mention: 3,
    event_reminder: 4, announcement: 5, rsvp: 6, chat_request: 7
  }

  scope :unread, -> { where(read_at: nil) }
  scope :recent, -> { order(created_at: :desc) }

  def mark_read!
    update!(read_at: Time.current) unless read_at?
  end
end
