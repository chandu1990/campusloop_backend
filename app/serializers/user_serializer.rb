class UserSerializer < ApplicationSerializer
  def as_json
    base = {
      id: object.id,
      email: object.email,
      first_name: object.first_name,
      last_name: object.last_name,
      full_name: object.full_name,
      role: object.role,
      batch_year: object.batch_year,
      alumni_of_institution: object.alumnus_of_institution?,
      branch: object.branch ? BranchSerializer.new(object.branch).as_json : nil,
      profile_photo_url: url_for_attachment(object.profile_photo),
      online_status: object.online_status,
      current_company: object.current_company,
      current_position: object.current_position
    }

    base[:active] = object.active if options[:admin]

    return base unless options[:detail]

    base.merge(
      bio: object.bio,
      skills: object.skills,
      interests: object.interests,
      social_links: object.social_links,
      achievements: object.achievements,
      contact_preferences: object.contact_preferences,
      last_seen_at: object.last_seen_at
    )
  end
end
