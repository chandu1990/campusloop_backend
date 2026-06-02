module Api
  module V1
    class UsersController < BaseController
      skip_before_action :authenticate_request!, only: %i[index show]
      before_action :optional_authenticate, only: %i[index show]

      def index
        users = current_tenant.users.active.signup_complete
        users = users.search_users(params[:q]) if params[:q].present?
        users = users.where(role: params[:role]) if params[:role].present?
        users = users.where(batch_year: params[:batch_year]) if params[:batch_year].present?
        users = users.where(branch_id: params[:branch_id]) if params[:branch_id].present?
        users = users.where("skills && ARRAY[?]::varchar[]", Array(params[:skills])) if params[:skills].present?
        users = users.where.not(id: current_user.id) if current_user

        render_paginated users.page(params[:page]).per(20), serializer: UserSerializer
      end

      def show
        user = current_tenant.users.find(params[:id])
        render json: { user: UserSerializer.new(user, detail: true).as_json }
      end

      def update
        user = current_tenant.users.find(params[:id])
        authorize_user!(user)
        return if performed?

        user.update!(profile_params)
        attach_profile_photo(user)
        render json: { user: UserSerializer.new(user.reload, detail: true).as_json }
      end

      def graduate
        user = current_tenant.users.find(params[:id])
        unless user.id == current_user.id || current_user.admin_or_staff?
          return render json: { error: "Forbidden" }, status: :forbidden
        end

        user.graduate!
        render json: {
          message: "You are now listed as an alumnus.",
          user: UserSerializer.new(user.reload, detail: true).as_json
        }
      rescue ActiveRecord::RecordInvalid
        render json: { error: "Only current students can mark as graduated" }, status: :unprocessable_entity
      end

      private

      def profile_params
        attrs = params.require(:user).permit(
          :first_name, :last_name, :bio, :batch_year, :branch_id, :alumni_of_institution,
          :current_company, :current_position, :online_status,
          skills: [], interests: [], social_links: {}, achievements: [], contact_preferences: {}
        )

        if attrs.key?(:alumni_of_institution)
          attrs[:alumni_of_institution] = ActiveModel::Type::Boolean.new.cast(attrs[:alumni_of_institution])
        end

        attrs
      end

      def attach_profile_photo(user)
        return unless params[:profile_photo].present?

        user.profile_photo.attach(params[:profile_photo])
      end

      def authorize_user!(user)
        return if user.id == current_user.id || current_user.admin_or_staff?

        render json: { error: "Forbidden" }, status: :forbidden and return
      end
    end
  end
end
