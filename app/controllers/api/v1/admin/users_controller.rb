module Api
  module V1
    module Admin
      class UsersController < BaseController
        before_action :authorize_admin!
        before_action :set_user, only: %i[update destroy]

        def index
          users = current_tenant.users.order(created_at: :desc)
          users = users.active unless params[:include_inactive] == "true"
          users = users.where(role: params[:role]) if params[:role].present?
          users = users.search_users(params[:q]) if params[:q].present?

          render_paginated users.page(params[:page]).per(20), serializer: UserSerializer, admin: true
        end

        def create
          role = params.dig(:user, :role).presence || "faculty"
          unless assignable_roles.include?(role)
            return render json: { error: "Invalid role" }, status: :unprocessable_entity
          end

          user = current_tenant.users.build(create_params.merge(role: role))
          password = params.dig(:user, :password).presence

          if password.present?
            user.password = password
            user.password_confirmation = params.dig(:user, :password_confirmation).presence || password
            user.email_verified_at = Time.current
          else
            temporary_password = SecureRandom.hex(32)
            user.password = temporary_password
            user.password_confirmation = temporary_password
          end

          user.save!

          UserInvitationService.new(user).send_invitation! if password.blank?

          render json: { user: UserSerializer.new(user, detail: true, admin: true).as_json }, status: :created
        end

        def bulk_create
          users = params[:users]
          if users.blank?
            return render json: { error: "No users provided" }, status: :unprocessable_entity
          end

          result = Admin::BulkUserImportService.new(
            tenant: current_tenant,
            actor: current_user,
            users: users,
            default_password: params[:default_password],
            default_role: params[:default_role]
          ).call

          render json: result
        end

        def update
          if params.dig(:user, :role).present? && !assignable_roles.include?(params[:user][:role])
            return render json: { error: "Invalid role" }, status: :unprocessable_entity
          end

          @user.update!(update_params)
          render json: { user: UserSerializer.new(@user.reload, detail: true, admin: true).as_json }
        end

        def destroy
          if @user.id == current_user.id
            return render json: { error: "You cannot deactivate your own account" }, status: :unprocessable_entity
          end

          if @user.admin? && current_tenant.users.admin.active.where.not(id: @user.id).none?
            return render json: { error: "Cannot deactivate the only admin account" }, status: :unprocessable_entity
          end

          @user.update!(active: false, online_status: :offline)
          head :no_content
        end

        private

        def set_user
          @user = current_tenant.users.find(params[:id])
        end

        def create_params
          params.require(:user).permit(
            :email, :password, :password_confirmation, :first_name, :last_name,
            :branch_id, :batch_year, :alumni_of_institution, :bio, :current_company, :current_position, :active
          ).tap do |attributes|
            attributes[:email] = attributes[:email].downcase if attributes[:email]
            attributes[:active] = true if attributes[:active].nil?
            cast_alumni_flag!(attributes)
          end
        end

        def update_params
          params.require(:user).permit(
            :email, :password, :password_confirmation, :first_name, :last_name,
            :role, :branch_id, :batch_year, :alumni_of_institution, :bio, :current_company, :current_position, :active
          ).tap do |attrs|
            cast_alumni_flag!(attrs)
            attrs[:email] = attrs[:email].downcase if attrs[:email]
            attrs.delete(:password) if attrs[:password].blank?
            attrs.delete(:password_confirmation) if attrs[:password_confirmation].blank?
          end
        end

        def cast_alumni_flag!(attrs)
          return unless attrs.key?(:alumni_of_institution)

          attrs[:alumni_of_institution] = ActiveModel::Type::Boolean.new.cast(attrs[:alumni_of_institution])
        end

        def assignable_roles
          if current_user.admin?
            User.roles.keys
          else
            User.roles.keys - ["admin"]
          end
        end

        def authorize_admin!
          return if current_user&.admin_or_staff?

          render json: { error: "Forbidden" }, status: :forbidden
        end
      end
    end
  end
end
