class PackingsController < ApplicationController
	   layout 'application'
	before_action :require_admin
	def re_pack
		
		packing = Packing.find(params[:id])
		orders = Order.where(:packing_id => params[:id], :state => "DA_XU_LY")
		orders.each do |o|
			o.state = "DANG_XU_LY"
			o.packing_id = nil
			
			o.save
		end
		packing.destroy
		
		redirect_to packings_url
	end
	def index
		
		@packings = Packing.order("id desc").page(params[:page]).per(50)
		
	end
	def update
	@packing = Packing.find(params[:id])
		@packing.attributes = packing_params
		if @packing.save
			flash[:notice] = "Cap nhat thanh cong!"
			
		else
			flash[:notice] = "Cap nhat lỗi!"
		end
		redirect_to packings_url
	end
	def finish_state
		packing = Packing.find(params[:id])
		packing.state = "HOAN_THANH"
		packing.save
		redirect_to packings_url
	end
	private
    def packing_params
      params.require(:packing).permit(:packing_id)
    end
end
