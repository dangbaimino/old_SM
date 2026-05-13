require 'ostruct' 
class AdjustmentsController < ApplicationController
	layout 'application'
	before_action :require_horn_admin
	def index
		@adjustments = Adjustment.all
		@adjustments = @adjustments.order(created_at: :desc).page(params[:page]).per(50)
	end
	def new
		@adjustment = Adjustment.new
		
	end
	def create
		@adjustment = Adjustment.new(adjustment_params)
		@adjustment.build_lines_from_file(params[:file]) unless params[:file].blank?
		if @adjustment.save
			
			flash[:notice] = "Tạo đơn hàng thành công!"
			if params.has_key?("CONTINUTE")
				redirect_to new_adjustment_url
			else
				redirect_to adjustments_url
			end
		else
			render :action => :new
		end
	end
	def edit
		@adjustment = Adjustment.find(params[:id])
	end
	def update
		@adjustment = Adjustment.find(params[:id])
		@adjustment.attributes = adjustment_params
#	@order.tracking = @order.tracking.last(22) if !@order.tracking.blank? && @order.tracking.size > 22	
#		@order.tracking_id = @order.tracking_id.last(22) if !@order.tracking_id.blank? && @order.tracking_id.size > 22
		if @adjustment.save
			flash[:notice] = "Cap nhat thanh cong!"
			redirect_to adjustments_url
		else
			render :action => :edit
		end
	end

	def update_quantity
		adjustment = Adjustment.find(params[:id])
		if adjustment.state == "CHO_DUYET"
			adjustment.state = "DA_XU_LY"
			adjustment.update_product_quantity		
			adjustment.save
		end
		redirect_to adjustments_url
	end
	private
	def adjustment_params
		 params.require(:adjustment).permit(:name, :adj_type, :state,
    	adjustment_lines_attributes: [
      :id,
      :product_id, 
      :product_code, # Thêm product_code
      :quantity,
      :_destroy
    ]
  )
	end
end