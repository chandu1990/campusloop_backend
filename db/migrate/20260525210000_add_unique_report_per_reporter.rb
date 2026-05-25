class AddUniqueReportPerReporter < ActiveRecord::Migration[8.0]
  def up
    execute <<~SQL.squish
      DELETE FROM reports a
      USING reports b
      WHERE a.id > b.id
        AND a.reporter_id = b.reporter_id
        AND a.reportable_type = b.reportable_type
        AND a.reportable_id = b.reportable_id
    SQL

    add_index :reports,
              %i[reporter_id reportable_type reportable_id],
              unique: true,
              name: "index_reports_on_reporter_and_reportable"
  end

  def down
    remove_index :reports, name: "index_reports_on_reporter_and_reportable"
  end
end
