require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.enable_reloading = false

  # Eager load code on boot. This eager loads most of Rails and
  # your application in memory, allowing both threaded web servers
  # and those relying on copy-on-write to perform better.
  # Rake tasks automatically ignore this option for performance.
  config.eager_load = true

  # Full error reports are disabled and caching is turned on.
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  # Ensures that a master key has been made available in either ENV["RAILS_MASTER_KEY"]
  # or in config/master.key. This key is used to decrypt credentials (and other encrypted files).
  config.require_master_key = true

  # Disable serving static files from the `/public` folder by default since
  # Apache or NGINX already handles this.
  #config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?
  config.public_file_server.enabled = true
  # Precompile assets on demand (in development) and fall back to the asset pipeline.
  config.assets.compile = false

  # Specifies the header that your server uses for sending files.
  # config.action_dispatch.x_sendfile_header = "X-Sendfile" # for Apache
  # config.action_dispatch.x_sendfile_header = "X-Accel-Redirect" # for NGINX

  # Store uploaded files on the local file system (see config/storage.yml for options).
  config.active_storage.service = :local

  # Mount Action Cable outside main process or domain.
  # config.action_cable.mount_path = nil
  # config.action_cable.url = "wss://example.com/cable"
  # config.action_cable.allowed_request_origins = [ "http://example.com", /http:\/\/example.*/ ]

  # --- PHẦN QUAN TRỌNG ---
  # Tắt hoàn toàn việc bắt buộc dùng HTTPS.
  config.force_ssl = false

  # Thêm tên miền và IP của bạn vào danh sách host được cho phép.
  config.hosts << "lanphuong.ddns.net"
  config.hosts << "192.168.3.113"
  # --- KẾT THÚC PHẦN QUAN TRỌNG ---
  
  # I18n.
  # config.i18n.fallbacks = true

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Log to STDOUT by default
  #config.logger = ActiveSupport::Logger.new(STDOUT)
  #  .tap  { |logger| logger.formatter = ::Logger::Formatter.new }
   # .then { |logger| ActiveSupport::TaggedLogging.new(logger) }

if ENV["RAILS_LOG_TO_STDOUT"].present?
  config.logger = ActiveSupport::Logger.new(STDOUT)
    .tap  { |logger| logger.formatter = ::Logger::Formatter.new }
    .then { |logger| ActiveSupport::TaggedLogging.new(logger) }
else
  config.logger = ActiveSupport::Logger.new(Rails.root.join("log", "#{Rails.env}.log"))
    .tap  { |logger| logger.formatter = ::Logger::Formatter.new }
    .then { |logger| ActiveSupport::TaggedLogging.new(logger) }
end

  # Log at a different logger level.
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  # Prepend all log lines with the following tags.
  config.log_tags = [ :request_id ]

  # ... các cấu hình khác cho mailer, cache ...
end