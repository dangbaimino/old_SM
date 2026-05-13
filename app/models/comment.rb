class Comment < ApplicationRecord
  # Một comment thuộc về một bài post.
  belongs_to :post
  
  # Một comment được tạo bởi một người dùng (User).
  belongs_to :poster, class_name: "User"

  # Một comment có thể đính kèm một ảnh.
  has_one_attached :image

  # Xóa các dòng code cũ của paperclip:
  # has_many :bssets, :as => :viewable, :dependent => :destroy
  # accepts_nested_attributes_for :bssets, :allow_destroy => true
end