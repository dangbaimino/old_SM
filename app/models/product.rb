require 'rubyXL/convenience_methods'  
class Product < ActiveRecord::Base
	belongs_to :group_pattern
	#has_many :product_images, :dependent => :destroy, :autosave => true
	#accepts_nested_attributes_for :product_images, :allow_destroy => true
	#has_many :product_items,  class_name: "ProductItem"
	#accepts_nested_attributes_for :product_items, :allow_destroy => true
	#has_many :active_product_items, -> {where  status: true }, class_name: "ProductItem"
	has_many :order_lines
	scope :needs_restock, -> {
	    where(:follow_quantity => true, :status => true).where("quantity < min_quantity")
	  }
	  scope :needs_follow, -> {
	    where(:follow_quantity => true, :status => true)
	  }

	  def pattern_code
	  		codes = code.split('_')
		  codes.pop
		  codes.join("_")

	  end
	def self.to_xls_needs_restock
		products_to_restock = Product.needs_restock.order(:code)
		workbook = RubyXL::Workbook.new
		worksheet = workbook[0]
  		worksheet.sheet_name = 'Sản phẩm cần bổ sung'
  		worksheet.add_cell(0, 0, 'Mẫu')
		worksheet.add_cell(0, 1, 'Mã')
		worksheet.add_cell(0, 2, 'Số lượng')
# Nhóm các sản phẩm theo mẫu
		
		products_grouped = products_to_restock.group_by do |p|
		  codes = p.code.split('_')
		  codes.pop
		  codes.join("_")
		end
		current_row = 1
		products_grouped.each do |pattern, products|
		start_row = current_row

		products.each do |product|
		  code_parts = product.code.split('_')
		  color_type = code_parts.length > 1 ? code_parts.last : ''
		  quantity_needed = product.min_quantity - product.quantity
		  
		  # Thêm Mẫu ở dòng đầu tiên của nhóm
		  worksheet.add_cell(current_row, 0, pattern) if current_row == start_row
		  worksheet.add_cell(current_row, 1, color_type)
		 # worksheet.add_cell(current_row, 1, product.code)
		  worksheet.add_cell(current_row, 2, quantity_needed)
		  
		  current_row += 1
		end

		# Thực hiện merge ô nếu nhóm có nhiều hơn 1 sản phẩm
		if products.size > 1
	#	worksheet.add_merged_cell(RubyXL::Reference.new(start_row, current_row - 1, 0, 0))
	   worksheet.merge_cells(start_row, 0, current_row - 1, 0)
		end
		end

		workbook
	end

	def self.to_xls_inventory
		products = Product.needs_follow.order(:code)
		workbook = RubyXL::Workbook.new
		worksheet = workbook[0]
  		worksheet.sheet_name = 'Kiểm kho'
  		worksheet.add_cell(0, 0, 'STT')
		worksheet.add_cell(0, 1, 'Mã')
		worksheet.add_cell(0, 2, 'SL Thực')
		worksheet.add_cell(0, 3, 'SL HT')
		products.each_with_index do |product, i|
		  
		  
		  # Thêm Mẫu ở dòng đầu tiên của nhóm
		  worksheet.add_cell(i+1, 0, i+1) 
		  worksheet.add_cell(i+1, 1, product.code)
		 # worksheet.add_cell(current_row, 1, product.code)
		  worksheet.add_cell(i+1, 3, product.quantity)
		end
		workbook

	end	
def product_group
	group_type_code = group_pattern.group_type_code
	group_type_code = "VI" if group_type_code.blank?
	group_type = GroupType.where(:code => group_type_code).first
	group_type = GroupType.first if group_type.blank?
	group_type
end


	def self.t_search(search)
		objects = self.where(" 1 = 1")
		objects = objects.where("code like '#{search.code.strip}%' ") unless search.code.blank?
		objects
	end
def self.clones(old_code, new_code, old_name, new_name)

	products = Product.where( " code like 'BD046%#{old_code}'")
	products.each do |p|
		np = Product.new
		np.code = p.code.gsub(old_code, new_code)
		np.name = p.name.gsub(old_name, new_name)
		np.group_pattern_id = p.group_pattern_id
		np.status = true
		np.save
	end


end
def self.update_name
	products = Product.where( " code like 'BD046%'")
	products.each do |p|
		if !p.code.include?("SRT")
			p.name = p.name.gsub(" Kia","")
			p.save
		end
	end
end
 def quantity_status
 	return 0 if follow_quantity == false
 	return -1 if quantity.blank? || (min_quantity > 0 && min_quantity > quantity)
 	return 1
 end
def gallery_images
		v_images = images
		tmp = {}
		v_images.each do |image|
			if image.include?("96.31.66.132")
				if tmp["SYSTEM"].blank?
					tmp["SYSTEM"] = [image]
				else
					tmp["SYSTEM"] << image
				end
			else
				last_s = nil #image.split("/").last.split(".").first.split("_").last#.split(/\d/).first
				if last_s.blank?
					last_s = "FIRST"
				end
				if tmp[last_s].blank?
					tmp[last_s] = [image]
				else
					tmp[last_s] << image
				end
			end
		
		end	
		tmp
	end	
def order_count
		tmp = 0
		order_lines = OrderLine.where(:product_id => id)
		order_lines.each do |ol|
			order = Order.where(:id => ol.order_id).first
			if !order.blank? && order.state != "HUY"
				tmp += ol.quantity if !ol.quantity.blank?
			end
		end
		tmp
	end
	def neworder_lines
		order_lines = OrderLine.where(:product_id => id).order(" id desc").limit(30)
		order_lines
	end
	
def group_pattern_url
		
		if group_pattern.blank?
			return ""
		else
			if group_pattern.image.blank? 
				return ""
			else
				return group_pattern.image
			end
		end
		
	end	
	def base_image_url
		tmp = []
		m_code = code.split(/\d/).first
		v_url = "/home/toanduc/SM/public/Images/#{m_code}"
		#tmp_url = "http://ducpm.ddns.net/Images/#{m_code}"
		tmp_url = "/Images/#{m_code}"
		v_code = code

		if  File.directory?("#{v_url}") && File.directory?("#{v_url}/#{v_code}")
			v_entries = Dir.entries("#{v_url}/#{v_code}")
			v_entries = v_entries.sort{|x,y| y <=> x}
			v_entries.each do |ve|
				return "#{tmp_url}/#{v_code}/#{ve}" if ve.upcase.include?("INDEX.JPG")
				if ve.upcase.include?(".JPG") || ve.upcase.include?(".PNG")
					tmp << "#{tmp_url}/#{v_code}/#{ve}"
				end
			end
		end
		if tmp.blank?
			return group_pattern_url
		else
		
			return tmp.first
		end
	end  
	

	def images
		
		tmp = []
		m_code = code.split(/\d/).first
		v_url = "/home/toanduc/SM/public/Images/#{m_code}"
		tmp_url = "/Images/#{m_code}"
		v_code = code

		if  File.directory?("#{v_url}") && File.directory?("#{v_url}/#{v_code}")
			v_entries = Dir.entries("#{v_url}/#{v_code}")
			v_entries = v_entries.sort{|x,y| y <=> x}
			v_entries.each do |ve|

if ve.upcase.include?(".JPG") || ve.upcase.include?(".PNG")
					tmp << "#{tmp_url}/#{v_code}/#{ve}"
				end
			end
		end
		tmp
	
	end
	
	def self.open_spreadsheet(file)
	  case File.extname(file.original_filename)
		when ".csv" then Roo::Spreadsheet.open(file.path)
		when ".xls" then Roo::Excel.new(file.path)
		when ".ods" then Roo::OpenOffice.new(file.path)	
		when ".xlsx" then Roo::Excelx.new(file.path)
		else raise "Unknown file type: #{file.original_filename}"
	  end
	end
end

