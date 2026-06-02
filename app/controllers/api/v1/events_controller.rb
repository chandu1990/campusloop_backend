module Api
  module V1
    class EventsController < BaseController
      before_action :set_event, only: %i[show update destroy rsvp rsvps]

      def index
        events = current_tenant.events.published_events.includes(:creator, :branch)
        events = events.upcoming if params[:filter] != "past"
        events = events.past if params[:filter] == "past"
        events = events.where(branch_id: params[:branch_id]) if params[:branch_id].present?

        render_paginated events.page(params[:page]).per(20), serializer: EventSerializer
      end

      def show
        render json: { event: EventSerializer.new(@event, current_user: current_user).as_json }
      end

      def create
        event = current_tenant.events.build(event_params.except(:creator_id))
        event.creator = resolve_event_creator
        event.save!
        attach_banner(event)
        render json: { event: EventSerializer.new(event, current_user: current_user).as_json }, status: :created
      end

      def update
        authorize_event!
        return if performed?

        reject_past_event_modification!
        return if performed?

        @event.update!(event_params)
        attach_banner(@event)
        render json: { event: EventSerializer.new(@event.reload, current_user: current_user).as_json }
      end

      def destroy
        authorize_event!
        return if performed?

        reject_past_event_modification!
        return if performed?

        @event.destroy!
        head :no_content
      end

      def rsvp
        rsvp = @event.event_rsvps.find_or_initialize_by(user: current_user)
        rsvp.status = params.require(:status)
        rsvp.save!
        render json: { event: EventSerializer.new(@event.reload, current_user: current_user).as_json }
      end

      def rsvps
        authorize_event_attendees!
        return if performed?

        records = @event.event_rsvps.includes(user: :branch).order(created_at: :desc)

        render json: {
          counts: {
            going: records.count { |r| r.going? },
            maybe: records.count { |r| r.maybe? },
            not_going: records.count { |r| r.not_going? }
          },
          going: records.select(&:going?).map { |r| EventRsvpSerializer.new(r).as_json },
          maybe: records.select(&:maybe?).map { |r| EventRsvpSerializer.new(r).as_json },
          not_going: records.select(&:not_going?).map { |r| EventRsvpSerializer.new(r).as_json }
        }
      end

      private

      def set_event
        @event = current_tenant.events.find(params[:id])
      end

      def event_params
        permitted = [
          :title, :description, :location, :starts_at, :ends_at,
          :status, :event_type, :branch_id, :max_attendees
        ]
        permitted << :creator_id if current_user.admin_or_staff?

        params.require(:event).permit(*permitted).tap do |attrs|
          next unless attrs[:creator_id].present? && current_user.admin_or_staff?

          attrs[:creator_id] = current_tenant.users.active.find(attrs[:creator_id]).id
        end
      end

      def resolve_event_creator
        if current_user.admin_or_staff? && params.dig(:event, :creator_id).present?
          return current_tenant.users.active.find(params[:event][:creator_id])
        end

        current_user
      end

      def attach_banner(event)
        return unless params[:banner].present?

        event.banner.attach(params[:banner])
      end

      def authorize_event!
        return if @event.creator_id == current_user.id || current_user.admin_or_staff?

        render json: { error: "Forbidden" }, status: :forbidden and return
      end

      def reject_past_event_modification!
        return unless @event.past?

        render json: { error: "Past events cannot be modified" }, status: :unprocessable_entity and return
      end

      def authorize_event_attendees!
        return if @event.creator_id == current_user.id || current_user.admin_or_staff?

        render json: { error: "Forbidden" }, status: :forbidden and return
      end
    end
  end
end
