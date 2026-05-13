# Pin npm packages by running ./bin/importmap

#pin "application"
#pin "@hotwired/turbo-rails", to: "turbo.min.js"
#pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
#pin "@stimulus-components/rails-nested-form", to: "@stimulus-components--rails-nested-form.js" # @5.0.0
#pin "@hotwired/stimulus", to: "@hotwired--stimulus.js" # @3.2.2
#pin "tinymce", preload: true
#pin_all_from "app/javascript/controllers", under: "controllers"


pin "application", preload: true
pin "@hotwired/turbo-rails", to: "turbo.min.js", preload: true
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js", preload: true
# --- PHẦN CẬP NHẬT ---
# Pin các thư viện đã được tải về vendor/javascript
# Cú pháp "tên-gói", to: "tên-file.js" sẽ trỏ đến vendor/javascript/tên-file.js
pin "@hotwired/stimulus", to: "@hotwired--stimulus.js", preload: true
pin "@stimulus-components/rails-nested-form", to: "@stimulus-components--rails-nested-form.js"
#pin "tinymce", to: "tinymce.min.js", preload: true
# --- KẾT THÚC PHẦN CẬP NHẬT ---

pin_all_from "app/javascript/controllers", under: "controllers"
pin "trix" # @2.1.15
pin "@rails/actiontext", to: "actiontext.esm.js"
#pin "@popperjs/core", to: "@popperjs--core.js", integrity: "sha384-bfekMOfeUlr1dHZfNaAFiuuOeD7r+Qh45AQ2HHJY7EAAI4QGJ6qx1Qq9gsbvS+60" # @2.11.8
#pin "bootstrap", integrity: "sha384-RrYZu0SIUSWw6KnQ9e4NU0mfuqJa4y/zsRQiX/eApHrP3kVWg3X3dvaWfR+oF0id" # @5.3.8
pin "@popperjs/core", to: "@popperjs--core.js" # @2.11.8
pin "bootstrap", to: "bootstrap.min.js" # @5.3.8