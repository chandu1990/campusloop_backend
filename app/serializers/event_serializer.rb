class EventSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      title: object.title,
      description: object.description,
      location: object.location,
      starts_at: object.starts_at,
      ends_at: object.ends_at,
      status: object.status,
      event_type: object.event_type,
      max_attendees: object.max_attendees,
      rsvps_count: object.rsvps_count,
      banner_url: url_for_attachment(object.banner),
      branch: object.branch ? BranchSerializer.new(object.branch).as_json : nil,
      creator: UserSerializer.new(object.creator).as_json,
      current_user_rsvp: current_rsvp,
      created_at: object.created_at
    }
  end

  private

  def current_rsvp
    return nil unless options[:current_user]

    object.event_rsvps.find_by(user_id: options[:current_user].id)&.status
  end
end
