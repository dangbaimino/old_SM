class HornOrderLine < ActiveRecord::Base
	belongs_to :horn_product
	belongs_to :horn_order
	attr_accessor :product_code
	def product
		return horn_product
	end
	def product_code
		return nil if horn_product_id.blank?
		return HornProduct.find(horn_product_id).code
	end

	def product_code=(attr)
		unless attr.blank?
			v_product = HornProduct.find_by_code(attr.strip)
			self.horn_product_id = v_product.id
		end
	end

	def order_line_image
		
		
			return nil if horn_product.blank?
			return horn_product.base_image_url	
			
		
		
		
	
	
	end
end

