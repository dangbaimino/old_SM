class HomeController < ApplicationController
  # Thêm before_action vào đây để bảo vệ chỉ riêng trang này
  before_action :require_user

  def index
   @orders = Order.where(state: "CHO_DUYET").order("created_at desc").all
  end
end