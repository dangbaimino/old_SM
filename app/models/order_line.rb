class OrderLine < ActiveRecord::Base
  belongs_to :order
  belongs_to :product
	attr_accessor :product_code
  # Mỗi order line có thể có một ảnh tùy chỉnh được upload.
  has_one_attached :image

  def display_image
    if self.image.attached?
      self.image
    elsif self.product&.images&.attached?
      self.product.images.first
    else
      # 'placeholder.png' là một file bạn đặt trong app/assets/images
      'placeholder.png'
    end
  end

	def attachment_from_url(url)
		self.attachment = open(url)
  end

	def order_line_image
		
		if image.blank? 
			return nil if product.blank?
			return product.base_image_url	
			
		end	
		return image
		
		
	
	
	end
  def product_code
	return nil if product_id.blank?
	return Product.find(product_id).code
  end
  
  def product_code=(attr)
	unless attr.blank?
		v_product = Product.find_by_code(attr.strip)
		self.product_id = v_product.id
				self.group_pattern_id = v_product.group_pattern_id
	end
  end

	def self.group_pattern_statistic(group_pattern_id)
OrderLine.find_by_sql( 
 
	"SELECT sum( quantity) as total_quantity, sum(sell_price  * quantity) as total_sell_price FROM order_lines where group_pattern_id = '#{group_pattern_id}' " ).first
	end
end

