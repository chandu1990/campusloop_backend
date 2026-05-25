Rails.application.routes.default_url_options[:host] = ENV.fetch("API_HOST", "localhost:3001")
