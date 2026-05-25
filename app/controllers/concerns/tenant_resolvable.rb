module TenantResolvable
  extend ActiveSupport::Concern

  included do
    before_action :set_current_tenant
  end

  private

  def set_current_tenant
    tenant = resolve_tenant
    unless tenant&.active?
      return render json: { error: "Tenant not found" }, status: :not_found
    end

    Current.tenant = tenant
    @current_tenant = tenant
  end

  def resolve_tenant
    return current_user.tenant if current_user

    slug = params[:tenant_slug] || params[:slug] || request.headers["X-Tenant-Slug"]
    Tenant.find_by(slug: slug) if slug.present?
  end

  def current_tenant
    @current_tenant
  end
end
