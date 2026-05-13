class Adjustment < ActiveRecord::Base
	has_many :adjustment_lines, dependent: :destroy
	accepts_nested_attributes_for :adjustment_lines, reject_if: :all_blank, allow_destroy: true
	STATUSES = {
   	"Chờ duyệt"   => :CHO_DUYET,
    "Đã xử lý"    => :DA_XU_LY
    
  }
	def build_lines_from_file(file)
    # Dùng transaction để đảm bảo an toàn dữ liệu  
	    transaction do
	      workbook = RubyXL::Parser.parse(file.path)
	      worksheet = workbook[0]

	      # Lặp qua từng dòng, bỏ qua dòng tiêu đề
			worksheet.each_with_index do |row, index|
				product = Product.find_by(code: row[0]&.value)
	        	next if product.blank?
	        	self.adjustment_lines.build(
          			product: product,
          			quantity: row[1]&.value.to_i
    			)
				
			end
    	end
	end
	def update_product_quantity
		adjustment_lines.each do |al|
			product = al.product
			unless al.quantity.blank?
				product.quantity = 0 if product.quantity.blank?
	  			if self.adj_type == "THEM"
	  				product.quantity += al.quantity
	  			elsif self.adj_type == "BOT"
	  				product.quantity -= al.quantity
	  			else
	  				product.quantity = al.quantity	
	  			end	
	  			product.quantity = 0 if product.quantity <= 0
	  			product.follow_quantity = true
	  			product.min_quantity = 2 if product.min_quantity.blank? || product.min_quantity == 0
	  			product.save
			end	
		end	
	end

end