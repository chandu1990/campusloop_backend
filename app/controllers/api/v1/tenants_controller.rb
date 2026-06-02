module Api
  module V1
    class TenantsController < BaseController
      skip_before_action :authenticate_request!, only: %i[show branding]
      skip_before_action :set_current_tenant, only: %i[show branding]
      before_action :optional_authenticate, only: %i[show branding]

      def show
        tenant = Tenant.find_by!(slug: params[:slug])
        render json: { tenant: TenantSerializer.new(tenant).as_json }
      end

      def branding
        tenant = Tenant.find_by!(slug: params[:slug])
        render json: { branding: tenant.branding }
      end

      def update
        authorize_admin!
        current_tenant.update!(tenant_params)
        render json: { tenant: TenantSerializer.new(current_tenant.reload).as_json }
      end

      private

      def tenant_params
        params.require(:tenant).permit(
          :name, :app_name, :logo_url, :primary_color, :secondary_color, :accent_color,
          :homepage_background_url, :institution_details, settings: {}
        )
      end

      def authorize_admin!
        return if current_user&.admin?

        render json: { error: "Forbidden" }, status: :forbidden
      end
    end
  end
end
