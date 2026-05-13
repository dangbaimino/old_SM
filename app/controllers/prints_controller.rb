class PrintsController < ActionController::Base
  layout 'print'
	helper_method :current_user_session, :current_user, :admin_roles, :order_roles

	def print_choduyet
	@orders = Order.where(:state => "CHO_DUYET").order(" id desc").all
end

def horn_inventory
	if params[:horn_product_ids].blank?
			ids = []
	else
		ids = params[:horn_product_ids].split(",")
	end

 	workbook = HornProduct.to_xlsx(ids)
  
    
    # Gửi file về cho trình duyệt
    send_data workbook.stream.read,
              filename: "kiemkhosung.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
		return

end

	def epack_order
		if params[:order_ids].blank?
			ids = []
		else
			ids = params[:order_ids].split(",")
		end
		@commit = params[:commit] 
		@orders = EpackOrder.where("id in (?) ", ids)
		
		
		if params[:commit] == "Next"
			@orders.each do |order|
				if order.state == "CHO_DUYET"
					order.state = "MOI_TAO"
				elsif order.state == "MOI_TAO"
					order.state = "DANG_XU_LY"
				elsif order.state == "DANG_XU_LY"
					order.state = "DA_XU_LY"
				end
				order.save
				
			end
		elsif params[:commit] == "SWITCH"
			@orders.each do |order|
				order.toggle!(:is_vnpost)
				order.save
			end

		elsif params[:commit] == "Previous"
			@orders.each do |order|
				if order.state == "MOI_TAO"
					order.state = "CHO_DUYET"
				elsif order.state == "DANG_XU_LY"
					order.state = "MOI_TAO"
				elsif order.state == "DA_XU_LY"
					order.state = "DANG_XU_LY"
				end
				order.save
			end
		elsif params[:commit] == "TRACKING"
			 workbook = EpackOrder.to_xlsx(ids)
  
    
    # Gửi file về cho trình duyệt
    send_data workbook.stream.read,
              filename: "tmp.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"

			
			return
		elsif	params[:commit] == "TRACKING1"
			workbook = EpackOrder.to_xlsx_sg(ids)
  
    
    # Gửi file về cho trình duyệt
    send_data workbook.stream.read,
              filename: "tmp.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
			return
		end
			redirect_to epack_orders_url
	end
def order
		if params[:order_ids].blank?
			ids = []
		else
			ids = params[:order_ids].split(",")
		end
		@commit = params[:commit] 
		@orders = Order.where("id in (?) ", ids)
		
		
		if params[:commit] == "Next"
			@orders.each do |order|
				if order.state == "CHO_DUYET"
					order.state = "MOI_TAO"
				elsif order.state == "MOI_TAO"
					order.state = "DANG_XU_LY"
				elsif order.state == "DANG_XU_LY"
					order.state = "DA_XU_LY"
				end
				order.save
				
			end
			

		elsif params[:commit] == "Previous"
			@orders.each do |order|
				if order.state == "MOI_TAO"
					order.state = "CHO_DUYET"
				elsif order.state == "DANG_XU_LY"
					order.state = "MOI_TAO"
				elsif order.state == "DA_XU_LY"
					order.state = "DANG_XU_LY"
				end
				order.save
			end
		elsif params[:commit] == "TRACKING"
			send_data Order.to_csv({:ids => ids}), {:filename => "tmp.csv"}
			return
		end
			redirect_to orders_url
		
	end
	
 private
    def current_user_session
      return @current_user_session if defined?(@current_user_session)
      @current_user_session = UserSession.find
    end

    def current_user
      return @current_user if defined?(@current_user)
      @current_user = current_user_session && current_user_session.user
    end
	def manager_roles
		[1,2]
	end
	def is_manager
		manager_roles.include?(current_user.role_id)
	end
end
