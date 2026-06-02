namespace :branding do
  desc "Update all tenants to use Kairos Global School color scheme"
  task update_kairos_colors: :environment do
    puts "Updating tenant branding to Kairos color scheme..."
    
    kairos_colors = {
      primary_color: "#1e3a5f",
      secondary_color: "#F5A142",
      accent_color: "#A8C960"
    }
    
    Tenant.find_each do |tenant|
      old_primary = tenant.primary_color
      old_secondary = tenant.secondary_color
      old_accent = tenant.accent_color
      
      tenant.update!(kairos_colors)
      
      puts "✓ Updated tenant: #{tenant.slug}"
      puts "  Primary (Navy): #{old_primary} → #{kairos_colors[:primary_color]}"
      puts "  Secondary (Orange): #{old_secondary} → #{kairos_colors[:secondary_color]}"
      puts "  Accent (Green): #{old_accent} → #{kairos_colors[:accent_color]}"
      puts ""
    end
    
    count = Tenant.count
    puts "✓ Successfully updated #{count} tenant#{'s' unless count == 1} to Kairos colors!"
    puts "\nButtons will be navy blue, and turn orange on hover."
    puts "Refresh your browser to see the new colors."
  end
end
