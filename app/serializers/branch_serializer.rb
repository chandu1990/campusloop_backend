class BranchSerializer < ApplicationSerializer
  def as_json
    {
      id: object.id,
      name: object.name,
      slug: object.slug,
      location: object.location,
      description: object.description,
      active: object.active
    }
  end
end
