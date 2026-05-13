require 'ostruct' 
class HornOrdersController < ApplicationController
	layout 'application'
	before_action :require_horn_admin

	def	create_epack
		order = HornOrder.find(params[:id])
		order.create_epack
		redirect_to horn_orders_url(:page => params[:page], :name => params[:name], :state => params[:state])
	end
	def pack_shipping_fee
		total_sales = 0 
		total_fee = 0		
		horn_packing = HornPacking.create(:state => "MOI_TAO", :total_order => 0)	
		non_packing_orders = HornOrder.where(" horn_packing_id is NULL and shipping_fee is NOT NULL " ).all
		non_packing_orders.each do |npo|
			total_sales += 1
			npo.horn_packing_id = horn_packing.id
			npo.save
		end
		horn_packing.total_order = total_sales 
		horn_packing.save
		redirect_to horn_orders_url	
	end	
	def index
		search_params = params.fetch(:search, {}).permit(:name,  :tracking, :id, :state, :date_range, :packing_id)
		if params[:search].nil?
  	search_params[:state] = 'CHO_DUYET'
	end
		@search = OpenStruct.new(search_params)

		 @status_counts = {
			'Cần xử lý' => HornOrder.where(state: 'MOI_TAO').count,
			'Đang xử lý' => HornOrder.where(state: 'DANG_XU_LY').count,
			'Đã xử lý' => HornOrder.where(state: 'DA_XU_LY').count
			}

		@horn_orders = HornOrder.all
		if params[:search].present?
			@horn_orders = @horn_orders.where("name LIKE ?", "%#{@search.name}%") if @search.name.present?
			@horn_orders = @horn_orders.where("tracking_id LIKE ?", "%#{@search.tracking}%") if @search.tracking.present?
			@horn_orders = @horn_orders.where(id: @search.id) if @search.id.present?
			@horn_orders = @horn_orders.where(packing_id: @search.packing_id) if @search.packing_id.present?
			if @search.date_range.present? 
				date_range_lambda = HornOrder::DATE_RANGES[@search.date_range]
		    if date_range_lambda
		      @horn_orders = @horn_orders.where(created_at: date_range_lambda.call)
		    end
			end
			if @search.state.present? && @search.state != 'Tất cả'
				@horn_orders = @horn_orders.where(state: @search.state) 
			end
		end
		@horn_orders = @horn_orders.order(created_at: :desc).page(params[:page])
	end

	def	next_state
		order = HornOrder.find(params[:id])
		pre_state = order.state
		if order.state == "MOI_TAO"
			order.state = "DANG_XU_LY"
			order.update_product_quantity
		elsif order.state == "DANG_XU_LY"
			order.state = "DA_XU_LY"
		end
		order.save
		redirect_to horn_orders_url(:state => pre_state)	
	end	
	def	previous_state
		order = HornOrder.find(params[:id])
		pre_state = order.state
		if order.state == "DANG_XU_LY"
			order.state = "MOI_TAO"
		elsif order.state == "DA_XU_LY"
			order.state = "DANG_XU_LY"
		end
		order.save
		redirect_to horn_orders_url(:state => pre_state)	
	end	
	def finish_state
		order = HornOrder.find(params[:id])
		pre_state = order.state
		order.state = "DA_XU_LY"
		order.save
		redirect_to horn_orders_url(:state => pre_state)	
	end
def clone
		horn_order = HornOrder.find(params[:id])
		@horn_order = HornOrder.new
		@horn_order.name = horn_order.name
		
		@horn_order.address = horn_order.address
	
		render :action => :new
	end

	def edit
		@horn_order = HornOrder.find(params[:id])
	end
	def new
		@horn_order = HornOrder.new
		@horn_order.vnship = false
	end
	def create
		@horn_order = HornOrder.new(horn_order_params)
		@horn_order.month = Time.now.month
		@horn_order.year = Time.now.year
		@horn_order.day = Time.now.mday
		if @horn_order.save
			
			flash[:notice] = "Tạo đơn hàng thành công!"
			if params.has_key?("CONTINUTE")
				redirect_to new_horn_order_url
			else
				redirect_to horn_orders_url
			end
		else
			render :action => :new
		end
	end
	def update
		@horn_order = HornOrder.find(params[:id])
		@horn_order.attributes = horn_order_params

		if @horn_order.save
			flash[:notice] = "Cap nhat thanh cong!"
			redirect_to horn_orders_url
		else
			render :action => :edit
		end
	end
	def huy
	@horn_order = HornOrder.find(params[:id])
		if @horn_order.state == "HUY"
			horn_order_lines = HornOrderLine.where(:horn_order_id => @horn_order.id)
			horn_order_lines.each do |p|
				p.destroy
			end
			@horn_order.destroy
		else
			@horn_order.state = "HUY"
			@horn_order.save

		end
		redirect_to horn_orders_url(:state => params[:state], :name => params[:name], :phone => params[:phone], :page => params[:page])	
	end
def destroy
		@horn_order = HornOrder.find(params[:id])
		if @horn_order.state == "HUY"
			horn_order_lines = HornOrderLine.where(:horn_order_id => @horn_order.id)
			horn_order_lines.each do |p|
				p.destroy
			end
			@horn_order.destroy
		else
			@horn_order.state = "HUY"
			@horn_order.save

		end
		redirect_to horn_orders_url(:state => params[:state], :name => params[:name], :phone => params[:phone], :page => params[:page])
	end 
	def show
		@horn_order = HornOrder.find(params[:id])
	end
private



    def horn_order_params
      params.require(:horn_order).permit(
  	:title, 
  	:quantity, 
  	:hs_code, 
  	:ioos_number,
  	:currency_type,
  	:hs_value,
  	:name, 
  	:process_state,  
  	:renew_count, 
  	:is_vnpost, 
  	:packing_id,
  	:source, 
  	:order_link, 
  	:facebook_link,
	:phone, 
	:state, 
	:s_ordered_at, 
	:address_1, 
	:address_2, 
	:address_3, 
	:address_city, 
	:address_state,  
	:address_zipcode, 
	:comment, 
	:email, 
	:tracking_id, 
	:destination_country,
 	:address, # Cho phép :address như một trường bình thường
    horn_order_lines_attributes: [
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

end
