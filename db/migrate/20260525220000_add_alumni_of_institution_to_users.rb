class AddAlumniOfInstitutionToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :alumni_of_institution, :boolean, null: false, default: false

    reversible do |dir|
      dir.up do
        execute <<~SQL.squish
          UPDATE users SET alumni_of_institution = true WHERE role = 1
        SQL
      end
    end
  end
end
