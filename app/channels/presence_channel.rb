class PresenceChannel < ApplicationCable::Channel
  def subscribed
    current_user.update!(online_status: :online, last_seen_at: Time.current)
    stream_from "presence_tenant_#{current_user.tenant_id}"
    broadcast_presence
  end

  def unsubscribed
    current_user.update!(online_status: :offline, last_seen_at: Time.current)
    broadcast_presence
  end

  private

  def broadcast_presence
    ActionCable.server.broadcast(
      "presence_tenant_#{current_user.tenant_id}",
      { user_id: current_user.id, status: current_user.online_status, last_seen_at: current_user.last_seen_at }
    )
  end
end
