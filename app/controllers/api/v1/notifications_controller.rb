module Api
  module V1
    class NotificationsController < BaseController
      def index
        notifications = current_user.notifications.for_tenant(current_tenant).recent
        notifications = notifications.unread if params[:unread] == "true"

        render_paginated notifications.page(params[:page]).per(30), serializer: NotificationSerializer
      end

      def mark_read
        notification = current_user.notifications.find(params[:id])
        notification.mark_read!
        render json: { notification: NotificationSerializer.new(notification).as_json }
      end

      def mark_all_read
        current_user.notifications.for_tenant(current_tenant).unread.find_each(&:mark_read!)
        head :no_content
      end
    end
  end
end
