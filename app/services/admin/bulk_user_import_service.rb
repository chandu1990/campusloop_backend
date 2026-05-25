module Admin
  class BulkUserImportService
    Result = Struct.new(:row, :email, :status, :user_id, :errors, keyword_init: true)

    def initialize(tenant:, actor:, users:, default_password: nil, default_role: "faculty")
      @tenant = tenant
      @actor = actor
      @users = users
      @default_password = default_password.presence
      @default_role = default_role.presence || "faculty"
    end

    def call
      return { created_count: 0, failed_count: 0, results: [] } if @users.blank?

      results = @users.each_with_index.map do |attributes, index|
        import_row(attributes, index + 1)
      end

      {
        created_count: results.count { |result| result[:status] == "created" },
        failed_count: results.count { |result| result[:status] == "failed" },
        results: results
      }
    end

    private

    def import_row(attributes, row_number)
      attrs = normalize_attributes(attributes)
      email = attrs[:email].to_s.downcase.presence

      role = attrs[:role].presence || @default_role
      unless assignable_roles.include?(role)
        return failure(row_number, email, ["Invalid role"])
      end

      password = attrs[:password].presence || @default_password
      invite_user = password.blank?
      password ||= SecureRandom.hex(32)

      user = @tenant.users.build(
        email: email,
        first_name: attrs[:first_name],
        last_name: attrs[:last_name],
        role: role,
        password: password,
        password_confirmation: password,
        batch_year: attrs[:batch_year],
        bio: attrs[:bio],
        current_company: attrs[:current_company],
        current_position: attrs[:current_position],
        branch_id: resolve_branch_id(attrs),
        active: attrs[:active].nil? ? true : ActiveModel::Type::Boolean.new.cast(attrs[:active]),
        email_verified_at: invite_user ? nil : Time.current
      )

      if user.save
        if invite_user
          UserInvitationService.new(user).send_invitation!
          success(row_number, email, user.id, invited: true)
        else
          success(row_number, email, user.id)
        end
      else
        failure(row_number, email, user.errors.full_messages)
      end
    rescue StandardError => e
      failure(row_number, email, [e.message])
    end

    def normalize_attributes(attributes)
      attrs = attributes.to_h.symbolize_keys
      attrs[:email] = attrs[:email].to_s.downcase if attrs[:email]
      attrs
    end

    def resolve_branch_id(attrs)
      return attrs[:branch_id] if attrs[:branch_id].present?

      branch_key = attrs[:branch_slug].presence || attrs[:branch].presence
      return if branch_key.blank?

      branch = @tenant.branches.find_by(slug: branch_key.to_s.downcase)
      branch ||= @tenant.branches.where("LOWER(name) = ?", branch_key.to_s.downcase).first
      branch&.id
    end

    def assignable_roles
      if @actor.admin?
        User.roles.keys
      else
        User.roles.keys - ["admin"]
      end
    end

    def success(row_number, email, user_id, invited: false)
      Result.new(
        row: row_number,
        email: email,
        status: "created",
        user_id: user_id,
        errors: []
      ).to_h.merge(invited: invited)
    end

    def failure(row_number, email, errors)
      Result.new(row: row_number, email: email, status: "failed", user_id: nil, errors: errors).to_h
    end
  end
end
