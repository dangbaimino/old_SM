class ApplicationController < ActionController::Base
include Search
  include CommonLib
  protect_from_forgery with: :exception
  before_action :require_user
helper_method :current_user, :logged_in?


   def current_user_session
      return @current_user_session if defined?(@current_user_session)
      @current_user_session = UserSession.find
    end
def order_manager_roles
      ['admin', 'quanlyxuong']
end
def admin_roles
                ["admin"]
        end
def admin_horn_roles
  ['admin', 'hangsung']
end
def admin_clother_roles
  [1, 18, 8]
end
def manager_roles
    ['admin', 'quanlydon']
  end
    def current_user
      return @current_user if defined?(@current_user)
      @current_user = current_user_session && current_user_session.user
    end
def require_manager
    if current_user.blank? || !manager_roles.include?(current_user.role)
      flash[:notice] = "Bạn không được phép xem trang bạn yêu cầu"

      redirect_back(fallback_location: root_path)
      #request.env["HTTP_REFERER"].blank? ? (redirect_to login_url) : (redirect_to :back) 
      return false
    end
  end

def require_order_manager
    if current_user.blank? || !order_manager_roles.include?(current_user.role)
      flash[:notice] = "Bạn không được phép xem trang bạn yêu cầu"
      
      #request.env["HTTP_REFERER"].blank? ? (redirect_to login_url) : (redirect_to :back) 
       redirect_back(fallback_location: root_path)
       # redirect_to login_url
      return false
    end
  end
    def require_clother_admin
    if current_user.blank? || !admin_clother_roles.include?(current_user.role_id)
      flash[:notice] = "Bạn không được phép xem trang bạn yêu cầu"
      redirect_back(fallback_location: root_path)
      #request.env["HTTP_REFERER"].blank? ? (redirect_to login_url) : (redirect_to :back) 
      return false
    end
  end
  def require_horn_admin
    if current_user.blank? || !admin_horn_roles.include?(current_user.role)
      flash[:notice] = "Bạn không được phép xem trang bạn yêu cầu"
      redirect_back(fallback_location: root_path)
     # request.env["HTTP_REFERER"].blank? ? (redirect_to login_url) : (redirect_to :back) 
      return false
    end
  end
  def require_admin
    if current_user.blank? || !admin_roles.include?(current_user.role)
      flash[:notice] = "Bạn không được phép xem trang bạn yêu cầu"
      redirect_back(fallback_location: root_path)
      #request.env["HTTP_REFERER"].blank? ? (redirect_to login_url) : (redirect_to :back) 
      return false
    end
  end

def keep_search   
    p_params = deepcopy(params)
    if p_params[:keep_search].blank?
      session[controller_name] = p_params
      params[:keep_search] = nil
    else
      if request.post?
      
      session[controller_name] = p_params
      else
      
      if session[controller_name].class == params.class
        
        session[controller_name].merge! p_params
        params.replace session[controller_name]
      else
        
        session[controller_name] = p_params
      end
      end
      params[:keep_search] = nil
    end
  end

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
    #@current_user ||= User.find_by(login: 'toannd')
  end

  def logged_in?
    !current_user.nil?
  end

  def require_user
    unless logged_in?
      flash[:alert] = "Bạn phải đăng nhập để truy cập trang này."
     # redirect_back(fallback_location: root_path)
      redirect_to login_path
    end
  end 
end
