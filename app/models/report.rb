class Report < ApplicationRecord
  include TenantScoped

  belongs_to :reporter, class_name: "User"
  belongs_to :reportable, polymorphic: true

  enum :status, { pending: 0, reviewed: 1, resolved: 2, dismissed: 3 }

  validates :reason, presence: true
  validates :reporter_id, uniqueness: { scope: %i[reportable_type reportable_id], message: "has already reported this content" }
end
