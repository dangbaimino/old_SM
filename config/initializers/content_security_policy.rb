Rails.application.configure do
  config.content_security_policy do |policy|
    # Lấy asset_host từ cấu hình để tránh hardcode
    asset_host = Rails.application.config.asset_host || ""

    policy.default_src :self, :https
    policy.font_src    :self, :https, :data
    policy.img_src     :self, :https, :data, asset_host # <-- Thêm asset_host
    policy.object_src  :none
    
    # Thêm asset_host và các nguồn khác bạn cần
    policy.script_src  :self, :https, :unsafe_inline, asset_host, "https://cdn.tiny.cloud"
    
    policy.style_src   :self, :https, :unsafe_inline, asset_host, "https://cdn.tiny.cloud"
    
    policy.connect_src :self, :https, "https://cdn.tiny.cloud", asset_host
  end
end
