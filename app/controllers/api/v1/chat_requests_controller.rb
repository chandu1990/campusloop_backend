module Api
  module V1
    class ChatRequestsController < BaseController
      def index
        requests = current_tenant.chat_requests.includes(:requester, :recipient).order(created_at: :desc)

        requests =
          case params[:direction]
          when "incoming"
            requests.incoming_for(current_user).pending
          when "outgoing"
            requests.outgoing_for(current_user).pending
          else
            requests.where(requester: current_user).or(requests.where(recipient: current_user)).pending
          end

        render json: {
          data: requests.map { |request| ChatRequestSerializer.new(request).as_json }
        }
      end

      def accept
        request = current_tenant.chat_requests.pending.find(params[:id])
        authorize_recipient!(request)

        chat = request.accept!
        MessagingService.notify_request_accepted(request, chat)

        render json: {
          chat: ChatSerializer.new(chat, current_user: current_user).as_json,
          chat_request: ChatRequestSerializer.new(request).as_json
        }
      end

      def decline
        request = current_tenant.chat_requests.pending.find(params[:id])
        authorize_recipient!(request)
        request.decline!

        render json: { chat_request: ChatRequestSerializer.new(request).as_json }
      end

      private

      def authorize_recipient!(request)
        return if request.recipient_id == current_user.id

        render json: { error: "Forbidden" }, status: :forbidden
      end
    end
  end
end
