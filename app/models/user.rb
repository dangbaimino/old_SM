class User < ActiveRecord::Base
has_many :posts
has_secure_password

  # Một phương thức đơn giản để kiểm tra người dùng có phải là admin không
  def admin?
    self.role == 'admin'
  end
end
