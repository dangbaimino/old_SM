class HornProduct < ActiveRecord::Base
	include TextParser
	
	def extract_code
    	self.class.extract_product_code(code)
  	end
	def self.t_search(search)
		objects = self.where(:status => true)
		objects = objects.where("code like '#{search.code.strip}%' ") unless search.code.blank?
		objects = objects.where("base_code like '#{search.base_code.strip}%' ") unless search.base_code.blank?
		objects
	end


def self.to_xlsx(ids)
		horn_products = HornProduct.where(id: ids).order("code asc")
		
		workbook = RubyXL::Workbook.new
		worksheet = workbook[0]
  		worksheet.sheet_name = 'Kiểm kho'
  		worksheet.add_cell(0, 0, 'STT')
		worksheet.add_cell(0, 1, 'Mã')
		worksheet.add_cell(0, 2, 'SL Thực')
		worksheet.add_cell(0, 3, 'SL HT')
		horn_products.each_with_index do |product, i|
		  # Thêm Mẫu ở dòng đầu tiên của nhóm
		  worksheet.add_cell(i+1, 0, i+1) 
		  worksheet.add_cell(i+1, 1, product.code)
		 # worksheet.add_cell(current_row, 1, product.code)
		  worksheet.add_cell(i+1, 3, product.quantity)
		end
		workbook
end

def self.import(file)
    # Dùng transaction để đảm bảo an toàn dữ liệu  
  transaction do
    workbook = RubyXL::Parser.parse(file.path)
    worksheet = workbook[0]

    # Lặp qua từng dòng, bỏ qua dòng tiêu đề
		worksheet.each_with_index do |row, index|
    	next if index == 0
			code = row[0]&.value
    	horn_product = HornProduct.where(:code => code).first
   		unless horn_product.blank? 
				quantity = row[1]&.value
				position  = row[2]&.value
				horn_product.quantity = quantity unless quantity.blank?
				horn_product.position = position
				horn_product.save
			end
		end
	end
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
		order_lines = HornOrderLine.where(:horn_product_id => id)
		order_lines.each do |ol|
			
				tmp += ol.quantity if !ol.quantity.blank?
		
		end
		tmp
	end
	def neworder_lines
		order_lines = HornOrderLine.where(:horn_product_id => id).order(" id desc").limit(30)
		order_lines
	end

	def base_image_url
		tmp = []
		v_url = "/home/toanduc/SM/public/Images/Horn"
		tmp_url = "/Images/Horn/"
		tmp_code = code
		pre_codes = ["2X", "5X", "6X", "10X", "100X"]
		pre_codes.each do |pre_code|
			if tmp_code.start_with?(pre_code)
				tmp_code = tmp_code.gsub(pre_code,"")
			end
		
		end
		
		if  File.directory?("#{v_url}") && File.directory?("#{v_url}/#{tmp_code}")
			v_entries = Dir.entries("#{v_url}/#{tmp_code}")
			v_entries = v_entries.sort{|x,y| y <=> x}
			v_entries.each do |ve|
				return "#{tmp_url}/#{tmp_code}/#{ve}" if ve.upcase.include?("INDEX.JPG")
				if ve.upcase.include?(".JPEG") || ve.upcase.include?(".JPG") || ve.upcase.include?(".PNG")
					tmp << "#{tmp_url}/#{tmp_code}/#{ve}"
				end
			end
		end
		return "" if tmp.blank?
		tmp.first
	end  
	
	def images
		
		tmp = []
		v_url = "/home/toanduc/SM/public/Images/Horn/"
		tmp_url = "/Images/Horn/"
		if  File.directory?("#{v_url}") && File.directory?("#{v_url}/#{code}")
			v_entries = Dir.entries("#{v_url}/#{code}")
			v_entries = v_entries.sort{|x,y| y <=> x}
			v_entries.each do |ve|

if ve.upcase.include?(".JPG") || ve.upcase.include?(".PNG")
					tmp << "#{tmp_url}/#{code}/#{ve}"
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

