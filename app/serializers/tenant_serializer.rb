class TenantSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      name: object.name,
      slug: object.slug,
      app_name: object.app_name,
      branding: object.branding,
      active: object.active
    }
  end
end
