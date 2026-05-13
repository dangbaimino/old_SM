class HornProductsController < ApplicationController
	layout 'application'
	before_action :require_horn_admin
	before_action :set_product, only: [ :edit, :update,  :clone, :quick_update, :detail] # Thêm :clone vào đây

	def index
		@search = Search.new
		@search.status = params[:status]
		@search.code = params[:code]
		@search.base_code = params[:base_code]
		@horn_products = HornProduct.t_search(@search).order(" code desc").page(params[:page]).per(50)


		 @product_code_counts = {
		'HA' => HornProduct.where("code LIKE ?", "HA%").count,
		'SR' => HornProduct.where("code LIKE ?", "SR%").count,
		'VT' => HornProduct.where("code LIKE ?", "VT%").count,
		'VC' => HornProduct.where("code LIKE ?", "VC%").count,
		'KT' => HornProduct.where("code LIKE ?", "KT%").count,
		'CO' => HornProduct.where("code LIKE ?", "CO%").count,
		'SH' => HornProduct.where("code LIKE ?", "SH%").count,
		'CA' => HornProduct.where("code LIKE ?", "CA%").count,
		'5XHA' => HornProduct.where("code LIKE ?", "5XHA%").count,
		'10XHA' => HornProduct.where("code LIKE ?", "10XHA%").count,
		'6XHA' => HornProduct.where("code LIKE ?", "6XHA%").count,
		'100XSH' => HornProduct.where("code LIKE ?", "100XSH%").count,
		'SET' => HornProduct.where("code LIKE ?", "SET%").count,
		'OT' => HornProduct.where("code LIKE ?", "OT%").count
  
    }
	end


def import

		
		

			HornProduct.import(params[:file])
			flash[:notice] = "Cập nhật số lượng thành công!"
			redirect_to horn_products_url(:code => params[:code], :base_code => params[:base_code])
end
	def clone
		@horn_product = @horn_product.dup
		render :new
	end


	def detail
		#@horn_product = Hornproduct.find(params[:id])
	end

	def new
		@horn_product = HornProduct.new
		@horn_product.status = true
		
	end

	def create
		@horn_product = HornProduct.new(horn_product_params)
		@horn_product.code = @horn_product.code.strip unless @horn_product.code.blank?    
		if @horn_product.save!
			flash[:notice] = "Tao moi sản phẩm thanh cong!"
			if params.has_key?("CONTINUTE")
				redirect_to new_horn_product_url
			else
				redirect_to horn_products_url
			end
		else
			render :action => :new
		end
	end

	def edit
		#@horn_product = Hornproduct.find(params[:id])
	end

	def update
		#@horn_product = Hornproduct.find(params[:id])
		@horn_product.attributes = horn_product_params
		if @horn_product.save
			flash[:notice] = "Cap nhat sản phẩm thanh cong!"
			redirect_to horn_products_url
		else
			render :action => :edit
		end
	end
  	def quick_update
		@horn_product.update_attributes(product_params) 
	end



private
	def set_product
		@horn_product = HornProduct.find(params[:id])
	end
    def horn_product_params
    	params.require(:horn_product).permit(:length,:keywords, :position, :base_price, :sell_price, :group_pattern_id, :product_size,:width, :weight, :code, :base_code, :sub_code, :no_prong, :color, :description, :status, :name,
											 :quantity)
	#params.require(:product).permit(:height, :group_pattern_id, :width, :weight, :code, :color, :description, :status, :name, :quantity, :product_images_attributes => [:attachment,:is_base, :_destroy, :id]) 
   end


end
