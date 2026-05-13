# Số thread tối đa mà Puma nên sử dụng
max_threads_count = ENV.fetch("RAILS_MAX_THREADS") { 5 }
min_threads_count = ENV.fetch("RAILS_MIN_THREADS") { max_threads_count }
threads min_threads_count, max_threads_count

# Môi trường mặc định là development
environment ENV.fetch("RAILS_ENV") { "development" }

# PID file, tên file sẽ thay đổi theo môi trường
pidfile ENV.fetch("PIDFILE") { "tmp/pids/server-#{ENV.fetch('RAILS_ENV')}.pid" }

# Cho phép restart server bằng lệnh `bin/rails restart`
plugin :tmp_restart

# --- PHẦN CẤU HÌNH THEO MÔI TRƯỜNG ---
if ENV.fetch("RAILS_ENV") == "production"
  # Cấu hình riêng cho môi trường PRODUCTION
  workers Integer(ENV.fetch("WEB_CONCURRENCY") { 2 })
  
  # Mặc định là port 9292, có thể bị ghi đè bởi biến môi trường PORT
  port ENV.fetch("PORT") { 9292 }
else
  # Cấu hình cho các môi trường khác (DEVELOPMENT)
  # Mặc định là port 3000, nhưng ưu tiên biến môi trường PORT (do `rails s -p` tạo ra)
  port ENV.fetch("PORT") { 3000 }
end