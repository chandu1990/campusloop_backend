class NotificationSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      notification_type: object.notification_type,
      title: object.title,
      body: object.body,
      data: object.data,
      read_at: object.read_at,
      created_at: object.created_at
    }
  end
end
