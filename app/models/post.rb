class Post < ApplicationRecord
  # Một bài post có nhiều comment. Nếu post bị xóa, các comment cũng sẽ bị xóa.
  has_many :comments, dependent: :destroy
  belongs_to :user
  # Một bài post có thể đính kèm nhiều ảnh.
  has_many_attached :images

  # Xóa các dòng code cũ của paperclip:
  # has_many :bssets, as: :viewable, dependent: :destroy
  # accepts_nested_attributes_for :bssets, :allow_destroy => true
end