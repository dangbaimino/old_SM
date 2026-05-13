class UsersController < ApplicationController
  layout 'application'
 before_action :require_admin # Yêu cầu quyền admin cho tất cả các action
  before_action :set_user, only: [:edit, :update, :destroy]

  def index
    @users = User.all
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to users_path, notice: 'Tạo người dùng thành công.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @user.update(user_params)
      redirect_to users_path, notice: 'Cập nhật người dùng thành công.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to users_path, notice: 'Xóa người dùng thành công.'
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  # Cho phép các tham số được gửi lên từ form
  def user_params
    params.require(:user).permit(:login, :email, :role, :password, :password_confirmation)
  end

  # Bộ lọc kiểm tra quyền admin
  def require_admin
    # Dùng `&.` để tránh lỗi nếu current_user là nil
    unless current_user&.admin?
      redirect_to root_path, alert: "Bạn không có quyền truy cập trang này."
    end
  end
end

