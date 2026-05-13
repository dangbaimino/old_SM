class SessionsController < ApplicationController
  # Bỏ qua bộ lọc require_user cho các action này
  # vì người dùng không cần đăng nhập để thấy trang login hoặc để thực hiện đăng nhập
  skip_before_action :require_user, only: [:new, :create]

  def new
    # Action này chỉ có nhiệm vụ hiển thị form login (app/views/sessions/new.html.erb)
  end

  def create
    # 1. Tìm user trong CSDL bằng username/login được gửi lên
    user = User.find_by(login: params[:login])

    # 2. Dùng phương thức .authenticate có sẵn của has_secure_password
    # Nó sẽ tự động so sánh mật khẩu đã mã hóa và trả về user nếu đúng, ngược lại trả về false
    if user &.authenticate(params[:password])
      # 3. Nếu xác thực thành công, lưu user.id vào session
      session[:user_id] = user.id
      redirect_to root_path, notice: 'Đăng nhập thành công!'
    else
      # 4. Nếu thất bại, hiển thị lại form login với thông báo lỗi
      flash.now[:alert] = 'Tên đăng nhập hoặc mật khẩu không đúng.'
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    # Xóa user_id khỏi session để đăng xuất
    session[:user_id] = nil
    redirect_to login_path, notice: 'Bạn đã đăng xuất!'
  end
end