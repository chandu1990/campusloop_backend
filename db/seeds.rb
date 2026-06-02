# Seed Gautami Connect - Initial tenant: Gautami Talent School

tenant = Tenant.find_or_create_by!(slug: "gautami-connect") do |t|
  t.name = "Gautami Talent School"
  t.app_name = "Gautami Connect"
  t.primary_color = "#1e3a5f"
  t.secondary_color = "#2563eb"
  t.homepage_background_url = "/images/gautami-campus.png"
  t.institution_details = "Gautami Talent School - Empowering students and alumni to connect, collaborate, and grow together."
  t.settings = { tagline: "Connect. Collaborate. Grow.", founded: "1990" }
end

main_branch = tenant.branches.find_or_create_by!(slug: "main-campus") do |b|
  b.name = "Main Campus"
  b.location = "Hyderabad, Telangana"
  b.description = "Primary campus of Gautami Talent School"
end

tenant.branches.find_or_create_by!(slug: "north-campus") do |b|
  b.name = "North Campus"
  b.location = "Secunderabad, Telangana"
end

admin = tenant.users.find_or_initialize_by(email: "admin@gautamiconnect.com")
admin.assign_attributes(
  password: "password123",
  password_confirmation: "password123",
  first_name: "Platform",
  last_name: "Admin",
  role: :admin,
  branch: main_branch,
  bio: "Gautami Connect platform administrator"
)
admin.save!
admin.update!(
  email_verified_at: admin.created_at,
  contact_preferences: { who_can_message: "requests_only" }
)

faculty = tenant.users.find_or_initialize_by(email: "faculty@gautamiconnect.com")
faculty.assign_attributes(
  password: "password123",
  password_confirmation: "password123",
  first_name: "Priya",
  last_name: "Sharma",
  role: :faculty,
  branch: main_branch,
  bio: "Computer Science Faculty",
  skills: %w[Programming AI Education],
  current_position: "Senior Faculty"
)
faculty.save!
faculty.update!(
  email_verified_at: faculty.created_at,
  contact_preferences: { who_can_message: "requests_only" },
  alumni_of_institution: true,
  batch_year: 2010
)

alumni = tenant.users.find_or_initialize_by(email: "alumni@gautamiconnect.com")
alumni.assign_attributes(
  password: "password123",
  password_confirmation: "password123",
  first_name: "Rahul",
  last_name: "Verma",
  role: :alumni,
  branch: main_branch,
  batch_year: 2015,
  bio: "Software Engineer and proud alumnus",
  skills: %w[Ruby React Cloud],
  current_company: "Tech Corp",
  current_position: "Senior Engineer",
  achievements: [{ title: "Best Alumni Award 2023", year: 2023 }]
)
alumni.save!
alumni.update!(email_verified_at: alumni.created_at)

student = tenant.users.find_or_initialize_by(email: "student@gautamiconnect.com")
student.assign_attributes(
  password: "password123",
  password_confirmation: "password123",
  first_name: "Ananya",
  last_name: "Reddy",
  role: :student,
  branch: main_branch,
  batch_year: 2026,
  bio: "Final year Computer Science student",
  skills: %w[Python MachineLearning]
)
student.save!
student.update!(email_verified_at: student.created_at)

sharath = tenant.users.find_or_initialize_by(email: "hosur.sharath@gmail.com")
sharath.assign_attributes(
  password: "password123",
  password_confirmation: "password123",
  first_name: "Sharath",
  last_name: "Hosur",
  role: :student,
  branch: main_branch,
  batch_year: 2006,
  bio: "Engineering Manager at Experian",
  current_company: "Experian",
  current_position: "Engineering Manager"
)
sharath.save!
sharath.update!(email_verified_at: sharath.created_at)

welcome_post = tenant.posts.find_or_create_by!(user: admin, content: "Welcome to Gautami Connect! 🎓 Connect with fellow students, alumni, and faculty. Share your achievements, discover events, and build your professional network.") do |p|
  p.branch = main_branch
end

tenant.events.find_or_create_by!(title: "Annual Alumni Meet 2025", creator: admin) do |e|
  e.description = "Join us for the annual alumni reunion. Network with fellow graduates and celebrate our institution's legacy."
  e.location = "Main Campus Auditorium"
  e.starts_at = 2.months.from_now
  e.ends_at = 2.months.from_now + 4.hours
  e.status = :published
  e.event_type = :alumni_meet
  e.branch = main_branch
end

tenant.events.find_or_create_by!(title: "Tech Hackathon 2025", creator: faculty) do |e|
  e.description = "48-hour hackathon for students and alumni. Build innovative solutions for education."
  e.location = "Innovation Lab, North Campus"
  e.starts_at = 1.month.from_now
  e.status = :published
  e.event_type = :hackathon
end

# Demo posts + content reports for admin moderation UI
spam_post = tenant.posts.find_or_create_by!(
  user: alumni,
  content: "Earn ₹50,000/week working from home! DM me for the secret link. Limited spots!!!"
) do |p|
  p.branch = main_branch
end

harassment_post = tenant.posts.find_or_create_by!(
  user: student,
  content: "Some people in our batch don't belong here. They should just leave the group."
) do |p|
  p.branch = main_branch
end

misinformation_post = tenant.posts.find_or_create_by!(
  user: alumni,
  content: "Official notice: exams cancelled next week. Spread the word!"
) do |p|
  p.branch = main_branch
end

[
  {
    reporter: student,
    reportable: spam_post,
    reason: "This looks like spam — unrelated money-making promotion.",
    status: :pending
  },
  {
    reporter: faculty,
    reportable: harassment_post,
    reason: "Targeted harassment toward other students.",
    status: :pending
  },
  {
    reporter: admin,
    reportable: misinformation_post,
    reason: "False claim about exam cancellation. Could cause confusion.",
    status: :reviewed
  },
  {
    reporter: alumni,
    reportable: welcome_post,
    reason: "Reported by mistake — this is a legitimate welcome post.",
    status: :dismissed
  }
].each do |attrs|
  report = tenant.reports.find_or_initialize_by(
    reporter: attrs[:reporter],
    reportable: attrs[:reportable]
  )
  report.assign_attributes(reason: attrs[:reason], status: attrs[:status])
  report.save!
end

spam_post.update!(reported_count: tenant.reports.where(reportable: spam_post).count)
harassment_post.update!(reported_count: tenant.reports.where(reportable: harassment_post).count)
misinformation_post.update!(reported_count: tenant.reports.where(reportable: misinformation_post).count)

puts "✅ Seeded Gautami Connect tenant with demo users"
puts "   Admin:   admin@gautamiconnect.com / password123 (chat: requests only)"
puts "   Faculty: faculty@gautamiconnect.com / password123 (chat: requests only)"
puts "   Alumni:  alumni@gautamiconnect.com / password123"
puts "   Student: student@gautamiconnect.com / password123"
puts "   Sharath: hosur.sharath@gmail.com / password123"
puts "   Reports: 2 pending, 1 reviewed, 1 resolved, 1 dismissed (Admin → Reports tab)"
puts ""
puts "   Chat request test (Sharath ↔ Platform Admin):"
puts "   1. Login as hosur.sharath@gmail.com → Network → message Platform Admin"
puts "   2. Login as admin@gautamiconnect.com → Messages → Accept the request"
