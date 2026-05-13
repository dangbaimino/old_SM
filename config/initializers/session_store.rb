# config/initializers/session_store.rb

# Session cookie mặc định của Rails là "session cookie" (không có expires),
# trên mobile khi tab bị OS suspend/kill rất dễ mất => bị out.
# Ta chuyển sang persistent cookie bằng expire_after.

Rails.application.config.session_store :cookie_store,
  key: "_sm_session",
  expire_after: 90.days,
  same_site: :lax,
  secure: (ENV["SESSION_COOKIE_SECURE"] == "true"),
  httponly: true
