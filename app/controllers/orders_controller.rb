require 'ostruct' 
class OrdersController < ApplicationController
	layout 'application'
before_action :require_manager

def index

	 # --- Phần tính toán số lượng cho các tab trạng thái ---
    # Đây là cách đơn giản, với CSDL lớn có thể tối ưu bằng 1 query duy nhất
	search_params = params.fetch(:search, {}).permit(:name, :phone, :tracking, :id, :state, :date_range, :source, :packing_id)
	if params[:search].nil?
  	search_params[:state] = 'CHO_DUYET'
	end
  @search = OpenStruct.new(search_params)
  @status_counts = {
	'Chờ duyệt' => Order.where(state: 'CHO_DUYET').count,
	'Cần xử lý' => Order.where(state: 'MOI_TAO').count,
	'Epacket' => Order.where(state: 'DANG_XU_LY', source: 'ETSY', is_vnpost: false).count,
	'SGLink' => Order.where(state: 'DANG_XU_LY', source: 'ETSY', is_vnpost: true).count,
	'Đang xử lý' => Order.where(state: 'DANG_XU_LY').count,
	'Đã xử lý' => Order.where(state: 'DA_XU_LY').count,
	'Hủy' => Order.where(state: 'HUY').count,
	'MOCKUP' => Order.where(state: 'CHO_DUYET', need_mockup: true).count

  }
	@orders = Order.all

 
   
	#if params[:search].present?
	@orders = @orders.where("name LIKE ?", "%#{@search.name}%") if @search.name.present?
	if @search.state.present? && @search.state != 'Tất cả'
		if @search.state == 'THUNG_TO'
			@orders =@orders.where(state: 'DANG_XU_LY', source: 'ETSY', is_vnpost: false)
		elsif @search.state == 'MOCKUP'
			@orders =@orders.where(state: 'CHO_DUYET', need_mockup: true)
		elsif @search.state == 'BUU_DIEN'
			
			@orders = @orders.where(state: 'DANG_XU_LY', source: 'ETSY', is_vnpost: true)
		else	
			@orders = @orders.where(state: @search.state) 
		end
	end
	@orders = @orders.where("phone LIKE ?", "%#{@search.phone}%") if @search.phone.present?
	@orders = @orders.where("tracking_id LIKE ?", "%#{@search.tracking}%") if @search.tracking.present?
	@orders = @orders.where(id: @search.id) if @search.id.present?
	@orders = @orders.where(packing_id: @search.packing_id) if @search.packing_id.present?
	@orders = @orders.where(source: @search.source) if @search.source.present? && @search.source != 'Tất cả'

	# Lọc theo khoảng thời gian
	if @search.date_range.present? #&& Order::DATE_RANGES[search_params[@search.date_range]]

		
  # Lấy lambda function từ Hash, dùng chính giá trị người dùng chọn làm key
		date_range_lambda = Order::DATE_RANGES[@search.date_range]
 
  # Chỉ thực hiện query nếu key hợp lệ (tức là date_range_lambda không phải nil)
  	if date_range_lambda
    	@orders = @orders.where(created_at: date_range_lambda.call)
  	end

	end
	#end
	@orders = @orders.order(created_at: :desc).page(params[:page]).per(50)
end


def	create_epack
		order = Order.find(params[:id])
		order.create_epack

		search_params = params.fetch(:search, {}).permit!
  	current_page = params[:page]

  	# Truyền lại cả hai tham số khi redirect
  	redirect_to orders_url(page: current_page, search: search_params)

		#redirect_to orders_url(:page => params[:page], search: params[:search])
	end


def create_packing
		packing_type = params[:packing_type]


		if packing_type == "THUNG_TO"
			orders = Order.joins(:epack_orders).where(" source like 'ETSY' or source like 'EBAY' ").where(state: 'DANG_XU_LY', epack_orders: { is_vnpost: false }).all
			
			horn_orders = HornOrder.joins(:epack_orders).where(state: 'DANG_XU_LY', epack_orders: { is_vnpost: false }).all
			if !orders.blank? || horn_orders.blank?
				v_count = orders.size + horn_orders.size
				packing = Packing.create(:order_count => v_count, :state => "DANG_XU_LY")
				orders.each do |order|
					order.packing_id = packing.id
					order.state = "DA_XU_LY"
					order.save
				end
				horn_orders.each do |horn_order|
					horn_order.packing_id = packing.id
					horn_order.state = "DA_XU_LY"
					horn_order.save
				end
			end
		else
			#orders = Order.where(:state => "DANG_XU_LY").where(" source like 'ETSY' or source like 'EBAY' ").where(:is_vnpost => true).all
		#	horn_orders = HornOrder.where(:state => "DANG_XU_LY").all
			orders = Order.joins(:epack_orders).where(" source like 'ETSY' or source like 'EBAY' ").where(state: 'DANG_XU_LY', epack_orders: { is_vnpost: true }).all
			
			horn_orders = HornOrder.joins(:epack_orders).where(state: 'DANG_XU_LY', epack_orders: { is_vnpost: true }).all

			unless orders.blank?
				v_count = orders.size + horn_orders.size
				packing = Packing.create(:order_count => v_count, :state => "DANG_XU_LY")
				orders.each do |order|
					order.packing_id = packing.id
					order.state = "DA_XU_LY"
					order.save
				end
				horn_orders.each do |horn_order|
					horn_order.packing_id = packing.id
					horn_order.state = "DA_XU_LY"
					horn_order.save
				end
			end
		end
		redirect_to orders_url(:state => "MOI_TAO")
	end
def update_tracking
	order = Order.find(params[:id])
	tracking = Tracking.where(:status => false).order("name asc").first
	unless tracking.blank?
		order.tracking_id = tracking.name
		tracking.status = true
		tracking.order_id = order.id
		order.save!
		tracking.save!
	end	
redirect_to orders_url(:page => params[:page], :state => params[:state])
end
def pack
	order = Order.find(params[:id])

		
	packing = Packing.create(:order_count => 1, :state => "DA_XU_LY")
	order.packing_id = packing.id
	order.state = "DA_XU_LY"
	order.save
	redirect_to orders_url(:state => "MOI_TAO")
end
def clone
		order = Order.find(params[:id])
		@order = Order.new
		@order.name = order.name
		@order.source = order.source
		@order.chat_link = order.chat_link
		@order.facebook_link = order.facebook_link
		@order.address = order.address
		@order.phone = order.phone
		
		
		
		@order.address_1 = order.address_1
		@order.address_city = order.address_city
		@order.ioos_number = order.ioos_number
		@order.address_state = order.address_state
		@order.address_zipcode = order.address_zipcode
		@order.destination_country = order.destination_country
		
		render :action => :new
	end

	


	def edit
		@order = Order.find(params[:id])
	end
	def new
		@order = Order.new
		@order.state = "CHO_DUYET"
		@order.need_mockup = false
	end
	def create
		@order = Order.new(order_params)
		@order.renew_count = 0
		@order.process_state = "MOI_TAO"
		if @order.save
			
			flash[:notice] = "Tạo đơn hàng thành công!"
			if params.has_key?("CONTINUTE")
				redirect_to new_order_url
			else
				redirect_to orders_url
			end
		else
			render :action => :new
		end
	end
	def	next_state
		order = Order.find(params[:id])
		pre_state = order.state
		if order.state == "CHO_DUYET"
			order.state = "MOI_TAO"
			if !params[:update_quantity].blank? && params[:update_quantity] == "true"
				order.add_product_quantity		
			end	
		elsif order.state == "MOI_TAO"
			order.state = "DANG_XU_LY"
			order.update_product_quantity
		elsif order.state == "DANG_XU_LY"
			order.state = "DA_XU_LY"
		end
		order.save
		redirect_to orders_url(search: {:state => pre_state})	
	end	
	def	previous_state
		order = Order.find(params[:id])
		pre_state = order.state
		if order.state == "MOI_TAO"
			order.state = "CHO_DUYET"
		elsif order.state == "DANG_XU_LY"
			order.state = "MOI_TAO"
		elsif order.state == "DA_XU_LY"
			order.state = "DANG_XU_LY"
		end
		order.save
		#redirect_to orders_url(:state => pre_state)	
		redirect_to orders_url(search: {:state => pre_state})	
	end	
	def update
		@order = Order.find(params[:id])
		@order.attributes = order_params
#	@order.tracking = @order.tracking.last(22) if !@order.tracking.blank? && @order.tracking.size > 22	
#		@order.tracking_id = @order.tracking_id.last(22) if !@order.tracking_id.blank? && @order.tracking_id.size > 22
		if @order.save
			flash[:notice] = "Cap nhat thanh cong!"
			redirect_to orders_url
		else
			render :action => :edit
		end
	end
	def huy
		@order = Order.find(params[:id])
		if @order.state == "HUY"
			order_lines = OrderLine.where(:order_id => @order.id)
			order_lines.each do |p|
				p.destroy
			end
			@order.destroy
		else
			@order.state = "HUY"
			@order.save

		end
		search_params = params.fetch(:search, {}).permit!
  	current_page = params[:page]

  	# Truyền lại cả hai tham số khi redirect
  	redirect_to orders_url(page: current_page, search: search_params)
		#redirect_to orders_url(:state => params[:state], :name => params[:name], :phone => params[:phone], :page => params[:page])	
	end
def destroy
		@order = Order.find(params[:id])
		if @order.state == "HUY"
			order_lines = OrderLine.where(:order_id => @order.id)
			order_lines.each do |p|
				p.destroy
			end
			@order.destroy
		else
			@order.state = "HUY"
			@order.save

		end
		search_params = params.fetch(:search, {}).permit!
  	current_page = params[:page]

  	# Truyền lại cả hai tham số khi redirect
  	redirect_to orders_url(page: current_page, search: search_params)
		#redirect_to orders_url(:state => params[:state], :name => params[:name], :phone => params[:phone], :page => params[:page])
	end 
	def show
		@order = Order.find(params[:id])
	end
private
	def order_params
  params.require(:order).permit(	:title, :quantity, :hs_code, :ioos_number, :name, :process_state,  :renew_count, :is_vnpost, :source, :chat_link, :facebook_link,:phone, 
	:state, :s_ordered_at, :currency_type, :need_mockup,
  	:hs_value, :address_1, :address_2, :address_3, :address_city, :address_state,  
	:address_zipcode, 
	:comment, 
	:email, 
	:tracking_id, 
	:destination_country,
 	:address, # Cho phép :address như một trường bình thường
    order_lines_attributes: [
      :id,
      :sell_price, 
      :product_id, 
      :product_code, # Thêm product_code
      :quantity,
      :image, 
      :_destroy
    ]
  )
end

#    def order_params
 #     params.require(:order).permit(:title, :quantity, :hs_code, :ioos_number, :name, :process_state,  :renew_count, :is_vnpost, :source, :s_process_id, :process_id, :s_process_id, :chat_link, :facebook_link,  :pay_for, 
#:phone, :state, :s_ordered_at, :address_1, :address_2, :address_3, :address_city, :address_state,  :address_zipcode, :comment, :email, :tracking_id, :destination_country,
# :address, :order_lines_attributes => [:attachment,:product_code, :quantity, :id,  :sell_price,:_destroy])
#    end

end
