class NotificationService
  def self.create(user:, tenant:, notification_type:, title:, body:, notifiable: nil, data: {})
    notification = Notification.create!(
      user: user,
      tenant: tenant,
      notification_type: notification_type,
      title: title,
      body: body,
      notifiable: notifiable,
      data: data
    )

    NotificationChannel.broadcast_to(user, NotificationSerializer.new(notification).as_json)
    notification
  end
end
