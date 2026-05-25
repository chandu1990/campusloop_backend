class EventRsvpSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      status: object.status,
      created_at: object.created_at,
      user: UserSerializer.new(object.user).as_json
    }
  end
end
