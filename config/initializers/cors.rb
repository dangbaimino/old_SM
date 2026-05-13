# config/initializers/cors.rb

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    # Cho phép truy cập từ tên miền của bạn qua HTTP
    origins 'http://lanphuong.ddns.net'

    # Cho phép tất cả các loại resource, header, và method
    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head]
  end
end