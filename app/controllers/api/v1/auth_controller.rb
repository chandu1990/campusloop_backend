module Api
  module V1
    class AuthController < BaseController
      skip_before_action :authenticate_request!, only: %i[register login confirm_email resend_confirmation set_password]
      skip_before_action :set_current_tenant, only: %i[register login confirm_email resend_confirmation set_password]

      def register
        tenant = Tenant.find_by!(slug: params.require(:tenant_slug))
        attributes = register_params
        role = attributes[:role].presence || "student"

        unless %w[student alumni].include?(role)
          return render json: { error: "Invalid role for self-registration" }, status: :unprocessable_entity
        end

        branch = tenant.branches.active.find_by(id: attributes[:branch_id])
        unless branch
          return render json: { error: "Please select a valid campus branch" }, status: :unprocessable_entity
        end

        user = tenant.users.build(
          attributes.merge(
            role: role,
            branch_id: branch.id,
            email_verified_at: nil,
            alumni_of_institution: role == "alumni"
          )
        )
        user.save!

        EmailVerificationService.new(user).send_confirmation!

        render json: {
          message: "Check your email to verify your account before signing in.",
          email: user.email,
          verification_required: true
        }, status: :created
      end

      def login
        tenant = Tenant.find_by!(slug: params.require(:tenant_slug))
        user = tenant.users.find_by(email: params.require(:email).downcase)

        unless user&.authenticate(params.require(:password))
          return render json: { error: "Invalid email or password" }, status: :unauthorized
        end

        if user.pending_password_setup?
          return render json: {
            error: "Please set your password using the invitation link sent to your email.",
            password_setup_required: true
          }, status: :forbidden
        end

        unless user.email_verified?
          return render json: {
            error: "Please verify your email before signing in.",
            verification_required: true,
            email: user.email
          }, status: :forbidden
        end

        user.update!(online_status: :online, last_seen_at: Time.current)
        token = JsonWebToken.encode(user_id: user.id, tenant_id: tenant.id)

        render json: { token: token, user: UserSerializer.new(user).as_json }
      end

      def confirm_email
        user = EmailVerificationService.confirm!(params.require(:token))
        render json: {
          message: "Email verified successfully. You can now sign in.",
          email: user.email
        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Invalid or expired verification link" }, status: :unprocessable_entity
      rescue ActiveRecord::RecordInvalid
        render json: { error: "Verification link has expired" }, status: :unprocessable_entity
      end

      def resend_confirmation
        tenant = Tenant.find_by!(slug: params.require(:tenant_slug))
        user = tenant.users.find_by(email: params.require(:email).downcase)

        unless user
          return render json: { message: "If that email is registered, a verification link has been sent." }
        end

        if user.email_verified?
          return render json: { message: "Email is already verified." }
        end

        EmailVerificationService.new(user).send_confirmation!
        render json: { message: "Verification email sent." }
      end

      def set_password
        user = UserInvitationService.accept!(
          params.require(:token),
          params.require(:password),
          params.require(:password_confirmation)
        )

        render json: {
          message: "Password set successfully. You can now sign in.",
          email: user.email
        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Invalid or expired invitation link" }, status: :unprocessable_entity
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: e.record.errors.full_messages.join(", ") }, status: :unprocessable_entity
      end

      def me
        render json: { user: UserSerializer.new(current_user).as_json }
      end

      def logout
        current_user.update!(online_status: :offline, last_seen_at: Time.current)
        head :no_content
      end

      private

      def register_params
        params.require(:user).permit(
          :email, :password, :password_confirmation, :first_name, :last_name,
          :role, :branch_id, :batch_year, :alumni_of_institution, :bio, :current_company, :current_position,
          skills: [], interests: [], social_links: {}, achievements: []
        ).tap do |p|
          p[:email] = p[:email].downcase if p[:email]
        end
      end
    end
  end
end
