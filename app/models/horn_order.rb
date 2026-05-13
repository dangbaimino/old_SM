class HornOrder < ActiveRecord::Base

	has_many :epack_orders, as: :packable, foreign_key: 'order_id', foreign_type: 'pack_type'
	has_many :horn_order_lines
	accepts_nested_attributes_for :horn_order_lines, :allow_destroy => true
	before_save :update_base_price

STATUSES = {
    
    
    "Cần xử lý"    => :MOI_TAO,
    "Đang xử lý"  => :DANG_XU_LY,
    "Đã xử lý"    => :DA_XU_LY
  }

 
  
  DATE_RANGES = {
    'Hôm nay'    => -> { Time.zone.now.all_day },
    'Hôm qua'    => -> { 1.day.ago.all_day },
    'Tuần này'   => -> { Time.zone.now.all_week },
    'Tuần trước' => -> { 1.week.ago.all_week },
    'Tháng này'  => -> { Time.zone.now.all_month }
  }

	def update_base_price
		tmp_price = 0
		horn_products.each do |k,v|
			v_product = HornProduct.where(:code => k).first
			if !v_product.blank? && !v_product.base_price.blank?
				tmp_price += v_product.base_price * v.to_i
			end	
		end
		self.base_price = tmp_price
	end
	def horn_products
		h_products = {}
		horn_order_lines.each do |ol|
			ol_temp = []
			v_product = ol.product
			v_product_code = v_product.code.upcase
			unless v_product_code.blank?
				if v_product_code.start_with?("SET")
					if v_product.sub_code.blank?
						sub_codes = []
					else

						sub_codes = v_product.sub_code.gsub(/\s+/, '').split(",")
					end
					h_product_codes = {}
					sub_codes.each do |sub_code|
						h_product_codes[sub_code] = ol.quantity	
					end	
				else
					h_product_codes = HornProduct.extract_product_code(v_product_code)
					base_code = h_product_codes.keys.first
					if !ol.quantity.blank? && !h_product_codes[base_code].blank?
						h_product_codes[base_code] = h_product_codes[base_code] * ol.quantity
					end
				end	
			end
			h_product_codes.keys.each do |pc|
				if 	h_products[pc].blank?
					h_products[pc] = h_product_codes[pc]	
				else
					h_products[pc] = +h_product_codes[pc]
				end
			end

		end
		h_products
	end
	def chat_link
		order_link
	end
	def order_lines
		return horn_order_lines
	end
	def create_epack
		v_epack_order = EpackOrder.create(:order_id => self.id, :state => "CHO_DUYET", :pack_type => "HornOrder", :is_vnpost => true) if epack_order.blank?
		v_epack_order
	end	
	def epack_order
		return EpackOrder.where(:order_id => self.id, :pack_type => "HornOrder").first
	end
	def total_price
		tp = 0
		horn_order_lines.each do |ol|
			if !ol.quantity.blank? && !ol.sell_price.blank?
				tp += ol.quantity * ol.sell_price
			end
		end
		tp
	end
	def update_order_at
		
			self.month = Time.now.month
			self.year = Time.now.year
			self.day = Time.now.mday
		
	end
	def update_product_quantity
		#horn_order_lines.each do |order_line|
		#	product = order_line.horn_product
		#	if !product.blank? && product.quantity > 0 && !order_line.quantity.blank? 
		#		if product.quantity <= order_line.quantity
		#			product.quantity = 0
		#		else
		#			product.quantity -= order_line.quantity
		#		end
		#		product.save
		#	end
		#end

		horn_products.each do |k,v|
			product = HornProduct.where(:code => k).first
			unless product.blank?
				product.quantity -= v
				product.quantity = 0 if product.quantity <= 0
				product.save	
			end
		end

	end
def self.t_search(options)
		objects = HornOrder.where(" 1 = 1" )
		objects = objects.where(:state => options.state) if !options.state.blank? && options.state != "ALL"
		objects = objects.where(" tracking_id like '%#{options.tracking_id}' ") unless options.tracking_id.blank?
		objects = objects.where(:packing_id => options.packing_id) unless options.packing_id.blank? 
		
		unless options.vnship.blank?
			if options.vnship == "VNSHIP"
				objects = objects.where(:vnship => true)
			elsif options.vnship == "AMSHIP"
				objects = objects.where(:vnship => false)
			end
		end
		
		objects = objects.where("name like '#{options.name.strip}%'") unless options.name.blank?
	
		unless options.created_at.blank?		
			if options.created_at == "HOMNAY"
				today = Time.now
			elsif options.created_at == "HOMQUA"
				today = Time.now.advance(:days => -1)	
			elsif options.created_at == "HOMKIA"
				today = Time.now.advance(:days => -2)
			end
			day = today.mday
			month = today.month
			year = today.year
			objects = objects.where(:day => day, :month => month, :year => year)
		end
	
	return objects
end

end

