class ProductsController < ApplicationController
	layout 'application'
	before_action :require_manager
	before_action :set_product, only: [ :edit, :update,  :clone, :quick_update, :detail] # Thêm :clone vào đây

	def index
		@search = Search.new
		@search.status = params[:status]
		@search.code = params[:code]
		@search.name = params[:name]
		@products = Product.t_search(@search).order(" created_at desc").page(params[:page]).per(25)
		product_ids = @products.pluck(:id)
		subquery = OrderLine.select("order_id, product_id, ROW_NUMBER() OVER(PARTITION BY product_id ORDER BY created_at DESC) as rn")
                      .where(product_id: product_ids)
  
		recent_order_lines = OrderLine.from(subquery, :order_lines)
                                .where("rn <= 30")

  # Lấy thông tin các order tương ứng
  		@recent_orders_by_product = Order.where(id: recent_order_lines.select(:order_id))
                                   .includes(order_lines: :product)
                                   .group_by { |order| order.order_lines.first.product_id }
 
	end

	def needs_follow
			@products = Product.needs_follow.order(" code")
			product_ids = @products.pluck(:id)
			@sales_in_last_30_days = OrderLine.where(created_at: 30.days.ago..Time.current )
                                    .where(product_id: product_ids)
                                    .group(:product_id)
                                    .sum(:quantity)
            


            @products_by_pattern = @products.group_by { |p| p.pattern_code }

  # Tính tổng số lượng bán trong tháng cho các mẫu mã có trên trang
  patterns_on_page = @products_by_pattern.keys
  @sales_by_pattern = Product.joins(:order_lines)
                             .where("products.code REGEXP ?", "^(#{patterns_on_page.join('|')})")
                             .where(order_lines: { created_at: 30.days.ago..Time.current })
                             .where(:follow_quantity => true, :status => true)
                             .group_by { |p| p.pattern_code }
                             .transform_values do |products|
                             	unique_products = products.uniq
                           		unique_products.sum do |p|
                             # Chỉ sum quantity của các order_lines nằm trong tháng hiện tại
                             p.order_lines.where(created_at: 30.days.ago..Time.current ).sum(:quantity)
                           	end
                           end
                             



	end

	def export_restock_list
		workbook = Product.to_xls_needs_restock
		send_data workbook.stream.read,
              filename: "Đơn hàng.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
	end

	def inventory
		workbook = Product.to_xls_inventory
		send_data workbook.stream.read,
              filename: "Kiem kho.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
	end

	def clone
   
    @product = @product.dup
	#@product.code = nil

   
    render :new
  end


	#def clone
	#	v_product = Product.find(params[:id])
	#	@product = Product.new
	#	@product.status = true
	#	@product.name = v_product.name
	#	@product.code = v_product.code
	#	@product.group_pattern_id = v_product.group_pattern_id
	#	render :action => :new
	#end
	def detail
		#@product = Product.find(params[:id])
	end

	def new
		@product = Product.new
		@product.status = true
		@product.name = params[:name]
	end

	def create
		@product = Product.new(product_params)
		@product.code = @product.code.strip unless @product.code.blank?    
		if @product.save!
			flash[:notice] = "Tao moi sản phẩm thanh cong!"
			if params.has_key?("CONTINUTE")
				redirect_to new_product_url
			else
				redirect_to products_url
			end
		else
			render :action => :new
		end
	end

	def edit
		#@product = Product.find(params[:id])
	end

	def update
		#@product = Product.find(params[:id])
		@product.attributes = product_params
		if @product.save
			flash[:notice] = "Cap nhat sản phẩm thanh cong!"
			redirect_to products_url
		else
			render :action => :edit
		end
	end
  	def quick_update
		#@product = Product.find(params[:id])
		@product.update_attributes(product_params) 
	end



private
	def set_product
		@product = Product.find(params[:id])
	end
    def product_params
	params.require(:product).permit(:height, :group_pattern_id, :width, :weight, :code, :color, :description, :status, :name, :quantity, :min_quantity, :follow_quantity, :product_images_attributes => [:attachment,:is_base, :_destroy, :id]) 
   end


end
