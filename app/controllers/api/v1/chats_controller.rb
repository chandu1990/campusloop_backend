module Api
  module V1
    class ChatsController < BaseController
      before_action :set_chat, only: %i[show messages create_message clear destroy]

      def index
        chat_ids = current_user.chat_participants.where(hidden_at: nil).select(:chat_id)
        chats = current_tenant.chats
                              .where(id: chat_ids)
                              .includes(:participants, :messages)
                              .order(updated_at: :desc)
                              .select { |chat| MessagingService.chat_visible_to?(current_user, chat) }
        render json: { data: chats.map { |c| ChatSerializer.new(c, current_user: current_user).as_json } }
      end

      def show
        authorize_participant!
        authorize_messaging!
        render json: { chat: ChatSerializer.new(@chat, current_user: current_user, detail: true).as_json }
      end

      def create
        if params[:recipient_id].present?
          recipient = current_tenant.users.find(params[:recipient_id])
          result = MessagingService.open_chat!(current_user: current_user, recipient: recipient)

          case result.kind
          when :chat
            render json: {
              status: "open",
              chat: ChatSerializer.new(result.chat, current_user: current_user).as_json
            }, status: :created
          when :request_sent
            render json: {
              status: "request_sent",
              message: result.message,
              chat_request: ChatRequestSerializer.new(result.chat_request).as_json
            }, status: :ok
          when :pending
            render json: {
              status: "request_pending",
              message: result.message,
              chat_request: ChatRequestSerializer.new(result.chat_request).as_json
            }, status: :ok
          when :incoming
            render json: {
              status: "request_incoming",
              message: result.message,
              chat_request: ChatRequestSerializer.new(result.chat_request).as_json
            }, status: :ok
          else
            render json: { error: result.message }, status: :forbidden
          end
        else
          chat = current_tenant.chats.create!(chat_type: :group, name: params.require(:name))
          participant_ids = Array(params[:participant_ids]) + [current_user.id]
          participant_ids.uniq.each do |uid|
            chat.chat_participants.create!(user_id: uid, joined_at: Time.current)
          end

          render json: { chat: ChatSerializer.new(chat, current_user: current_user).as_json }, status: :created
        end
      end

      def messages
        authorize_participant!
        authorize_messaging!
        messages = @chat.messages.with_attached_attachment.includes(:user).order(created_at: :asc).page(params[:page]).per(50)
        render_paginated messages, serializer: MessageSerializer
      end

      def create_message
        authorize_participant!
        authorize_messaging!
        message = @chat.messages.build(message_params.merge(user: current_user))
        attach_blob_from_signed_id(message) if params[:attachment_signed_id].present?
        attach_attachment(message) if params[:attachment].present?
        message.save!
        current_user.chat_participants.find_by(chat: @chat)&.update!(hidden_at: nil)
        render json: { message: MessageSerializer.new(message).as_json }, status: :created
      end

      def clear
        authorize_participant!
        @chat.messages.destroy_all
        head :no_content
      end

      def destroy
        authorize_participant!
        participant = @chat.chat_participants.find_by!(user: current_user)
        participant.update!(hidden_at: Time.current)

        if @chat.chat_type_direct?
          other = @chat.participants.find { |user| user.id != current_user.id }
          MessagingService.reset_connection_between!(current_user, other) if other
        end

        head :no_content
      end

      private

      def set_chat
        @chat = current_tenant.chats.find(params[:id])
      end

      def message_params
        params.require(:message).permit(:content, :message_type, :gif_url)
      end

      def attach_blob_from_signed_id(message)
        blob = ActiveStorage::Blob.find_signed!(params[:attachment_signed_id])
        message.attachment.attach(blob)
        message.message_type = message_type_for(blob.content_type)
      end

      def attach_attachment(message)
        return unless params[:attachment].present?

        uploaded = params[:attachment]
        message.attachment.attach(uploaded)
        message.message_type = message_type_for(uploaded.content_type)
      end

      def message_type_for(content_type)
        return :video if content_type.to_s.start_with?("video/")
        return :image if content_type.to_s.start_with?("image/")

        :file
      end

      def authorize_participant!
        return if @chat.participants.exists?(id: current_user.id)

        render json: { error: "Forbidden" }, status: :forbidden
      end

      def authorize_messaging!
        return if MessagingService.can_message_in_chat?(current_user, @chat)

        render json: { error: "Chat request must be accepted before messaging." }, status: :forbidden
      end
    end
  end
end
