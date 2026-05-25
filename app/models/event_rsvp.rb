class EventRsvp < ApplicationRecord
  belongs_to :event
  belongs_to :user

  enum :status, { going: 0, maybe: 1, not_going: 2 }

  validates :user_id, uniqueness: { scope: :event_id }

  after_commit :refresh_going_count, on: %i[create update destroy]
  after_save_commit :schedule_reminder, if: :should_schedule_reminder?

  private

  def refresh_going_count
    event.update_column(:rsvps_count, event.event_rsvps.going.count)
  end

  def should_schedule_reminder?
    going? && (saved_change_to_id? || saved_change_to_status?)
  end

  def schedule_reminder
    return if event.starts_at <= 1.hour.from_now

    EventReminderJob.set(wait_until: event.starts_at - 1.hour).perform_later(id)
  end
end
