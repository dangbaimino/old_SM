require 'ostruct' 
class DailyProductsController < ApplicationController
	layout 'application'
	def index
		@daily_products = DailyProduct.all
		@daily_products = @daily_products.order(created_at: :desc).page(params[:page]).per(50)
	end
	def new
		@daily_product = DailyProduct.new
		
	end
	def create
		@daily_product = DailyProduct.new(daily_product_params)
		@daily_product.build_lines_from_file(params[:file]) unless params[:file].blank?
		if @daily_product.save
		
			flash[:notice] = "Tạo đơn hàng thành công!"
			if params.has_key?("CONTINUTE")
				redirect_to new_daily_product_url
			else
				redirect_to daily_products_url
			end
		else
			render :action => :new
		end
	end
	def edit
		@daily_product = DailyProduct.find(params[:id])
	end
	def update
		@daily_product = DailyProduct.find(params[:id])
		@daily_product.attributes = adjustment_params
#	@order.tracking = @order.tracking.last(22) if !@order.tracking.blank? && @order.tracking.size > 22	
#		@order.tracking_id = @order.tracking_id.last(22) if !@order.tracking_id.blank? && @order.tracking_id.size > 22
		if @daily_product.save
			flash[:notice] = "Cap nhat thanh cong!"
			redirect_to daily_products_url
		else
			render :action => :edit
		end
	end

	
	private
	def daily_product_params
		 params.require(:daily_product).permit(:name, :source,
    	daily_product_lines_attributes: [
      :id,
      :product_id, 
      :product_code, # Thêm product_code
      :quantity,
      :_destroy
    ]
  )
	end
end