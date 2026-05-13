class DailyProduct < ActiveRecord::Base
	has_many :daily_product_lines, dependent: :destroy
	accepts_nested_attributes_for :daily_product_lines, reject_if: :all_blank, allow_destroy: true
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
				next if row.nil?
				product_code          =  row[0]&.value
        		#quantity                  = cell(row, 1)&.strip
        		 quantity      = row[1]&.value

        		 next if product_code.blank? || quantity.blank?
        		 product_code = product_code.strip
        		 quantity = quantity.to_i
				product = Product.find_by(code: product_code)
	        	next if product.blank?
	        	self.daily_product_lines.build(
          			product: product,
          			quantity: quantity
    			)
				
			end
    	end
	end
	
end