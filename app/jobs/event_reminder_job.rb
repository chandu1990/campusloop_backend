class EventReminderJob < ApplicationJob
  queue_as :default

  def perform(event_rsvp_id)
    rsvp = EventRsvp.find_by(id: event_rsvp_id)
    return unless rsvp&.going?

    event = rsvp.event
    return if event.starts_at < Time.current

    NotificationService.create(
      user: rsvp.user,
      tenant: event.tenant,
      notification_type: :event_reminder,
      title: "Event starting soon: #{event.title}",
      body: "#{event.title} starts at #{event.starts_at.strftime('%B %d, %I:%M %p')}",
      notifiable: event,
      data: { event_id: event.id }
    )
  end
end
