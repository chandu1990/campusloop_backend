module TenantScoped
  extend ActiveSupport::Concern

  included do
    belongs_to :tenant
    validates :tenant, presence: true

    scope :for_tenant, ->(tenant) { where(tenant: tenant) }
  end
end
