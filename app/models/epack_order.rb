class EpackOrder < ActiveRecord::Base
	
	belongs_to :packable, polymorphic: true, foreign_key: 'order_id', foreign_type: 'pack_type'
	def v_order
		if pack_type == "HornOrder"
			return HornOrder.where(:id => order_id).first
		elsif pack_type == "Order"
			return Order.where(:id => order_id).first
		end
	end
	
	def self.to_xlsx_sg(order_ids) 
		epack_orders = EpackOrder.find(order_ids)
		workbook = RubyXL::Workbook.new
		worksheet = workbook[0]
		worksheet.sheet_name = 'Kiểm kho'

		worksheet.add_cell(0, 0, 'Sender Reference')
		worksheet.add_cell(0, 1, 'Service code')
		worksheet.add_cell(0, 2, 'Send to business name line 1 ')
		worksheet.add_cell(0, 3, 'Send to address line 1 ')
		worksheet.add_cell(0, 4, 'Send to address line 2 ')
		worksheet.add_cell(0, 5, 'Send to address line 3')
		worksheet.add_cell(0, 6, 'Send to city')
		worksheet.add_cell(0, 7, 'Send to state')
		worksheet.add_cell(0, 8, 'Send to postcode')
		worksheet.add_cell(0, 9, 'Send to country ')
		worksheet.add_cell(0, 10, 'Send to phone ')
		worksheet.add_cell(0, 11, 'Weight')
		worksheet.add_cell(0, 12, 'Length')
		worksheet.add_cell(0, 13, 'Width')
		worksheet.add_cell(0, 14, 'Height')
		worksheet.add_cell(0, 15, 'Declare value currency')
		worksheet.add_cell(0, 16, 'Shipment Value Protection')
		worksheet.add_cell(0, 17, 'Type of Goods ')
		worksheet.add_cell(0, 18, 'Good description ')
		worksheet.add_cell(0, 19, 'Item content description')
		worksheet.add_cell(0, 20, 'Declared Value')
		worksheet.add_cell(0, 21, 'Item quantity ')
		worksheet.add_cell(0, 22, 'Item country')
		worksheet.add_cell(0, 23, 'HS/HTS code ')
		worksheet.add_cell(0, 24, 'Sender pays VAT ')
		worksheet.add_cell(0, 25, 'IOSS number')

		worksheet.add_cell(1, 0, 'STT')
		worksheet.add_cell(1, 1, 'Mã sản phẩm')
		worksheet.add_cell(1, 2, 'Số lượng')

		epack_orders.each_with_index do |epack_order, index|
			order = epack_order.v_order
			worksheet.add_cell(index + 2, 0, "#{epack_order.id}-#{order.name.strip}")
		  	worksheet.add_cell(index + 2, 1, "QSM")
		  	worksheet.add_cell(index + 2, 2, "#{order.name.strip}")
			worksheet.add_cell(index + 2, 3, "#{order.address_1.strip}")
			worksheet.add_cell(index + 2, 4, "")			
			worksheet.add_cell(index + 2, 5, "")			
			worksheet.add_cell(index + 2, 6, order.address_city.strip.to_s)	
			worksheet.add_cell(index + 2, 7, "#{order.address_state.strip}")
			worksheet.add_cell(index + 2, 8,"#{order.address_zipcode.strip}")
			worksheet.add_cell(index + 2, 9,  order.destination_country.strip.to_s)
			worksheet.add_cell(index + 2, 10, order.phone.blank? ? 0 : order.phone)
			worksheet.add_cell(index + 2, 11, "0.03")	
			worksheet.add_cell(index + 2, 12, "10"	)			
			worksheet.add_cell(index + 2, 13,"10"	)
			worksheet.add_cell(index + 2, 14,	"2")
			v_currency_type = order.currency_type.blank? ? "USD" : order.currency_type
			worksheet.add_cell(index + 2, 15,	v_currency_type)
			worksheet.add_cell(index + 2, 16,	"")
			worksheet.add_cell(index + 2, 17,	"G")
			worksheet.add_cell(index + 2, 18,	"Lifestyle Products")
			worksheet.add_cell(index + 2, 19, order.title	)

			v_quantiy = 0
			v_hs_value = 0
			if order.quantity.blank? || order.quantity == 1
				v_hs_value = order.hs_value.blank? ? "20" : order.hs_value
				v_quantiy = 1
			else	
				if order.hs_value.blank?
					if order.quantity < 4
						v_hs_value =	15*order.quantity.to_f
					else
						v_hs_value =	55
					end
				else
					v_hs_value = order.hs_value
				end	
				v_quantiy =  order.quantity
			end
			worksheet.add_cell(index + 2, 20, v_hs_value	)
			worksheet.add_cell(index + 2, 21,	v_quantiy)

			worksheet.add_cell(index + 2, 22, "VN"		)
			worksheet.add_cell(index + 2, 23,	 order.hs_code)
			worksheet.add_cell(index + 2, 24,	"")
			if order.ioos_number.blank?					
				worksheet.add_cell(index + 2, 25,	"")
			else
				worksheet.add_cell(index + 2, 25,	order.ioos_number)
			end
			
		end

	
		workbook
	end

	def self.to_xlsx(order_ids)
		epack_orders = EpackOrder.where(id: order_ids)
		workbook = RubyXL::Workbook.new
		worksheet = workbook[0]
		worksheet.sheet_name = 'Kiểm kho'


		# Tạo hàng tiêu đề
		worksheet.add_cell(0, 0, 'order name')
		worksheet.add_cell(0, 1, 'income shipment name')
		worksheet.add_cell(0, 2, 'income shipment code')
		worksheet.add_cell(0, 3, 'return address')
		worksheet.add_cell(0, 4, 'service')
		worksheet.add_cell(0, 5, 'tracking number')
		worksheet.add_cell(0, 6, 'package name')

		worksheet.add_cell(0, 7, 'price')
		worksheet.add_cell(0, 8, 'weight')
		worksheet.add_cell(0, 9, 'length')
		worksheet.add_cell(0, 10, 'width')
		worksheet.add_cell(0, 11, 'height')
		worksheet.add_cell(0, 12, 'insurance')
		worksheet.add_cell(0, 13, 'receiver name')
		worksheet.add_cell(0, 14, 'receiver phone')
		worksheet.add_cell(0, 15, 'receiver email')
		worksheet.add_cell(0, 16, 'receiver address')
		worksheet.add_cell(0, 17, 'receiver city')
		worksheet.add_cell(0, 18, 'receiver state')
		worksheet.add_cell(0, 19, 'receiver post code')
		worksheet.add_cell(0, 20, 'receiver country')
		worksheet.add_cell(0, 21, 'tax code')
		worksheet.add_cell(0, 22, 'ioss number')
		worksheet.add_cell(0, 23, 'item name')
		worksheet.add_cell(0, 24, 'quantity')
		worksheet.add_cell(0, 25, 'item price')
		worksheet.add_cell(0, 26, 'item description')
		worksheet.add_cell(0, 27, 'item hscode')
		worksheet.add_cell(0, 28, 'customer_note')



		epack_orders.each_with_index do |epack_order, index|
			order = epack_order.v_order
			worksheet.add_cell(index + 1, 0, "#{epack_order.id}-#{order.name.strip}")
		  	worksheet.add_cell(index + 1, 1, " ")
		  	worksheet.add_cell(index + 1, 2, " ")
			worksheet.add_cell(index + 1, 3, "96A Dinh Cong - Hoang Mai - Ha Noi")
			if order.destination_country =="United States" || order.destination_country == "United State"
				worksheet.add_cell(index + 1, 4,"Epacket xanh")
			else
				worksheet.add_cell(index + 1, 4,"Epacket")
			end			
			worksheet.add_cell(index + 1, 5, "")	

			#worksheet.add_cell(index + 1, 6, order.title.blank? ? "Car key case" : order.title)	

			if order.title.blank?
				tmp_title = "Chua khai bao"
			else
				v_title = order.title.strip.downcase.gsub(/\s+/, ' ')
				if v_title == "card wallet"
					tmp_title = 	"Card Wallet"	

				elsif v_title == "key fob cover"
					tmp_title = 	"Key Fob Cover"	
				elsif v_title == "bag charm"
					tmp_title = 	"Bag Charm"	
				elsif 	 v_title == "watch straps" || v_title == "watch band"
					tmp_title = 	"Watch Strap"
				elsif v_title == "phone case"
					tmp_title = 	"Phone Case"			
				elsif v_title == "hair fork"		
					tmp_title = 	"Hair Fork- Fashion accessory"
				elsif 	v_title == "scarf ring"		
					tmp_title = 	"Scarf Ring – Fashion accessory"
				elsif 	v_title == "necklace"	
					tmp_title = 	"Necklace – Imitation Jewellery"
				elsif 	v_title.include?("spoons")
					tmp_title = 	v_title
				else
					tmp_title = "TH moi"		
				end
				
			end
			worksheet.add_cell(index + 1, 6, tmp_title)	

			# Tong gia tien
			if order.quantity.blank?
				worksheet.add_cell(index + 1, 7, -1)
			elsif order.quantity == 1 || order.quantity == 2
				worksheet.add_cell(index + 1, 7, 1)			
			elsif  order.quantity == 3 || order.quantity == 4
				worksheet.add_cell(index + 1, 7, 2)
			elsif  order.quantity == 5 || order.quantity == 6		
				worksheet.add_cell(index + 1, 7, 3)
			elsif  order.quantity > 6 && order.quantity < 11
				worksheet.add_cell(index + 1, 7, 4)
			else
				worksheet.add_cell(index + 1, 7, -1)	
			end		
			
			worksheet.add_cell(index + 1, 8,"60")
			worksheet.add_cell(index + 1, 9,  "15")
			worksheet.add_cell(index + 1, 10, "10")
			worksheet.add_cell(index + 1, 11, "2")	
			worksheet.add_cell(index + 1, 12, "No"	)
			worksheet.add_cell(index + 1, 13, order.name	)
			worksheet.add_cell(index + 1, 14, order.phone)
			worksheet.add_cell(index + 1, 15,	"")
			worksheet.add_cell(index + 1, 16,	order.address_1.strip)
			worksheet.add_cell(index + 1, 17,	order.address_city.to_s.strip)
			worksheet.add_cell(index + 1, 18,	"#{order.address_state.strip}")
			worksheet.add_cell(index + 1, 19, "#{order.address_zipcode.strip}"	)
			worksheet.add_cell(index + 1, 20,  order.destination_country.strip.to_s	)
			worksheet.add_cell(index + 1, 21,	"")
			worksheet.add_cell(index + 1, 22, "")	
			worksheet.add_cell(index + 1, 23, tmp_title)	
			# so luong va gia tien
			if order.quantity.blank?
				worksheet.add_cell(index + 1, 24,	-1)
			else
				worksheet.add_cell(index + 1, 24, order.quantity)		
			end	
			# Tong gia tien
			if order.quantity.blank?
				worksheet.add_cell(index + 1, 25,	0)
			elsif order.quantity == 1
				worksheet.add_cell(index + 1, 25, 1)			
			elsif  order.quantity == 2 || order.quantity == 4 || order.quantity == 6
				worksheet.add_cell(index + 1, 25, 0.5)
			elsif  order.quantity == 3	
				worksheet.add_cell(index + 1, 25, 0.7)
			elsif  order.quantity == 5	
				worksheet.add_cell(index + 1, 25, 0.6)	
			elsif  order.quantity > 6 || order.quantity < 11
				worksheet.add_cell(index + 1, 25, (4 / order.quantity))
			else
				worksheet.add_cell(index + 1, 25, -1)	
			end	

			
			hs_title = "Chua khai bao"
			if order.title.blank?
				hs_title = "Chua khai bao"
			else
				v_title = order.title.strip.downcase.gsub(/\s+/, ' ')
				if v_title == "card wallet"
					hs_title = 	"Articles of a kind normally carried in the pocket or handbag (wallets)"		
				elsif v_title == "key fob cover"

					hs_title = 	"Similar containers (key cases)"
				elsif v_title == "bag charm"
					hs_title = 	"Bag Charm made of leather, used as accessory for bags or keychains"		
				elsif 	 v_title == "watch straps" || v_title == "watch band"
					hs_title = 	"Watch strap"
				elsif v_title == "phone case"
					hs_title = 	"Similar containers (phone cases)"			
				elsif v_title == "hair fork"		
					hs_title = 	"Hair Pin (Hair Fork)- Fashion accessory, not containing precious metal or stone. Used as hair accessory. Country of origin: Vietnam."
				elsif 	v_title == "scarf ring"		
					hs_title = 	"Scarf Ring – Fashion accessory, not containing precious metal or stone. Used to hold scarves as a fashion accessory. Country of origin: Vietnam."
				elsif 	v_title == "necklace"	
					hs_title = 	"Necklace – Imitation Jewellery, without precious metals or stones. Used as a fashion accessory. Country of origin: Vietnam"
				elsif 	v_title.include?("spoons")
					hs_title = 	v_title.gsub("spoons", "Ceramic spoons")
				else
					hs_title = "TH moi"		
				end
				
			end
			worksheet.add_cell(index + 1, 26, hs_title)			

			#if order.hs_code.blank?
			#	worksheet.add_cell(index + 1, 27, "42023200")	
			#else
			#	worksheet.add_cell(index + 1, 27, order.hs_code)	
			#end
			if order.title.blank?
				worksheet.add_cell(index + 1, 27, "Chua khai bao")	
			else
				v_title = order.title.strip.downcase.gsub(/\s+/, ' ')
				if v_title == "card wallet"
					worksheet.add_cell(index + 1, 27, "420231")
				elsif v_title == "key fob cover"
					worksheet.add_cell(index + 1, 27, "420231")
				elsif v_title == "bag charm"
					worksheet.add_cell(index + 1, 27, "420500")	
					
				elsif 	 v_title == "watch straps" || v_title == "watch band"
					worksheet.add_cell(index + 1, 27, "911390")
				elsif v_title == "phone case"
					worksheet.add_cell(index + 1, 27, "420231")	
				elsif v_title == "hair fork"
					worksheet.add_cell(index + 1, 27, "961511")			
					
				elsif 	v_title == "scarf ring"		
					worksheet.add_cell(index + 1, 27, "961511")		
				elsif 	v_title == "necklace"	
					worksheet.add_cell(index + 1, 27, "711790")		
				elsif 	v_title.include?("spoons")
					worksheet.add_cell(index + 1, 27, "691200")
				else
					worksheet.add_cell(index + 1, 27, "Chua khai bao")	
				end
			end	

			worksheet.add_cell(index + 1, 28, "note")	
		end
		workbook
	end
  # --- LOGIC IMPORT ---
	def self.import(file)
    # Dùng transaction để đảm bảo an toàn dữ liệu  
	    transaction do
	      workbook = RubyXL::Parser.parse(file.path)
	      worksheet = workbook[0]

	      # Lặp qua từng dòng, bỏ qua dòng tiêu đề
			worksheet.each_with_index do |row, index|
	        	next if index == 0
				pack_code = row[0]&.value
	        	pack_order = EpackOrder.where(:id => pack_code.split("-").first).first
	       		unless pack_order.blank? 
					tmp = row[1]&.value
					#tracking = row[6]&.value
					tracking = row[7]&.value
					pack_order.tracking_id = tmp
					order = pack_order.v_order
					order.tracking_id = tracking
					order.epacket_code = tmp
					first_tmp = tmp.first(8)
					last_tmp = tmp.last(7)
					tmp =  tmp.gsub(first_tmp,"").gsub(last_tmp,"")
					order.epacket_id = tmp
					shipping_fee = row[15]&.value
					unless shipping_fee.blank?
						order.shipping_fee = shipping_fee.to_f
					end
					order.save
					pack_order.save
				end
			end
    	end
	end

	def self.import_sg(file)
    # Dùng transaction để đảm bảo an toàn dữ liệu
		transaction do
		  workbook = RubyXL::Parser.parse(file.path)
		  worksheet = workbook[0]
		  
		  worksheet.each_with_index do |row, index|
		    next if index == 0 || index == 1
		    pack_code = row[2]&.value
			pack_order = EpackOrder.where(:id => pack_code.split("-").first).first
			unless pack_order.blank? 
				tmp = row[0]&.value
				tracking = row[1]&.value
				pack_order.tracking_id = tmp
				order = pack_order.v_order
				order.tracking_id = tracking
				order.epacket_code = tmp
				order.save
				pack_order.save
			end
		  end
		end
	end

	def self.import_price(file)
		# Dùng transaction để đảm bảo an toàn dữ liệu
		transaction do
			workbook = RubyXL::Parser.parse(file.path)
			worksheet = workbook[0]
			# Lặp qua từng dòng, bỏ qua dòng tiêu đề
			worksheet.each_with_index do |row, index|
				next if index == 0
				pack_code = row[3]&.value
				unless pack_code.blank?
					pack_order = EpackOrder.where(:id => pack_code.split("-").first).first
					unless pack_order.blank? 
						order = pack_order.v_order
						shipping_fee = row[14]&.value
						unless shipping_fee.blank?
							order.shipping_fee = shipping_fee.to_f*1000
						end
						order.save
					end	
				end	
			end
		end	
	end
	
	def self.to_csv_sg(options={})
		header = ["order name",	"income shipment name",	]
		CSV.generate({}) do |csv|
			csv << header
			ids = options[:ids]
			unless ids.blank? 
				ids.each do |v_id|
					tmp = []
					epack_order = EpackOrder.find(v_id)
					order = epack_order.v_order
					tmp << "#{epack_order.id}-#{order.name.strip}"
					tmp << "QSM"
					tmp << "#{order.name.strip}"
					tmp << order.address_1.strip
					tmp << ""
					tmp << ""
					tmp << order.address_city.strip.to_s
					tmp << "#{order.address_state.strip}"
					tmp << "'#{order.address_zipcode.strip}"
					tmp << order.destination_country.strip.to_s
					tmp << "0"
					tmp << "0.03"
					tmp << "10"
					tmp << "10"
					tmp << "2"
					tmp << "USD"
					tmp << ""
					tmp << "G"
					tmp << "Lifestyle Products"
					tmp << order.title
					
					if order.quantity.blank? || order.quantity == 1
						tmp << 20
						tmp << 1
					else	
						if order.quantity < 4 
							tmp << (15*order.quantity.to_f)
						else
							tmp << 55
						end
						tmp << order.quantity
					end
					
					
					tmp << "VN"	
					tmp << order.hs_code
					
					
					
					if order.ioos_number.blank?
						tmp << ""
						tmp << ""
					else
						tmp << ""
						tmp << order.ioos_number	
					end
					csv << tmp			
				end
			end
			
		end	
	end
	
	def self.to_csv(options={})
 header = ["order name",	"income shipment name",	"income shipment code",	"return address",	"service","package name",	"price"	, "weight",
 "length",	"width",	"height",	"insurance",	"receiver name",	"receiver phone",	"receiver address",	"receiver city",	
 "receiver state",	"receiver post code",	"receiver country",	"tax code",	"item name",	"quantity",	"item price",
 "item link", "item hscode", "customer_note"]
	

	CSV.generate({}) do |csv|
		csv << header
		
		ids = options[:ids]
		unless ids.blank? 
			ids.each do |v_id|
				tmp = []
				epack_order = EpackOrder.find(v_id)
				order = epack_order.v_order
				
				tmp << "#{epack_order.id}-#{order.name.strip}"
				tmp << ""
				tmp << ""
				tmp << "96A Dinh Cong - Hoang Mai - Ha Noi"
				
				if epack_order.pack_type == "Order"
					if order.destination_country =="United States" || order.destination_country == "United State"
					
						tmp << "Epacket xanh"
					else
						tmp << "Epacket"
					end
					tmp << ""
					if order.title.blank?
						tmp << "Car key case"
					else
						tmp << order.title
					end
				else
					if order.destination_country =="United States" || order.destination_country == "United State"
						tmp << "SingPost"
					else
						tmp << "Epacket"
					end
					tmp << ""
					tmp << "Spoons"
				end
				tmp << 10
				tmp << "60"
				tmp << "15"
				tmp << "10"
				tmp << "2"
				tmp << "No"
				
				#if order.ioos_number.blank?
				tmp << order.name
			#	else
			#		tmp << "#{order.name}-#{order.ioos_number}"
			#	end
				
				tmp << order.phone
				tmp << ""
				tmp << order.address_1.strip
				tmp << order.address_city.strip.to_s
				tmp << "#{order.address_state.strip}"
				tmp << "#{order.address_zipcode.strip}"
				tmp << order.destination_country.strip.to_s
				tmp << ""
				tmp << order.ioos_number
				if epack_order.pack_type == "Order"
					if order.title.blank?
						tmp << "Car key case"
					else
						tmp << order.title
					end
				else
					tmp << "Spoons"
				end
				
				if order.quantity.blank? || order.quantity == 1
						
					tmp << 1
					tmp << 20
				else	
					tmp << order.quantity
					if order.quantity < 4 
						tmp << (15*order.quantity.to_f)
					else
						tmp << 55
					end
					
				end
					
				if epack_order.pack_type == "Order"
					if order.title.blank?
						tmp << "Car key Case Handmade item"
					else
						tmp << "#{order.title} Handmade item"
					end
					
				else
					tmp << "Spoons Handmade items"
				end
				if order.hs_code.blank?
					tmp << "42023200"
				else
					tmp << order.hs_code
				end
				tmp << "note"
				csv << tmp
			end
				
		end
	end
end

	# Ban cu
	def self.to_csv2(options={})
 header = ["order code",	"order name",	"total price",	"return address",	"service",	"package code",	"package name",	"package status",	"warehouse"	, "receiver name",
 "receiver phone",	"receiver address",	"receiver city",	"receiver state",	"receiver zip",	"receiver country",	"receiver note",	"item name",	
 "price",	"weight",	"weight unit",	"quantity",	"item link",	"length",	"width",	"height",
 "size unit",	"tracking number",	"total weight"]

	CSV.generate({}) do |csv|
		csv << header
		
		ids = options[:ids]
		unless ids.blank? 
			ids.each do |v_id|
				tmp = []
				epack_order = EpackOrder.find(v_id)
				order = epack_order.v_order
				tmp << ""
				tmp << "#{epack_order.id}-#{order.name.strip}"
				tmp << 10
				tmp << "Ha Noi"
				tmp << "2"
				tmp << ""
				tmp << "Car key case"
				tmp << ""
				tmp << "1"
				if order.ioos_number.blank?
					tmp << order.name
				else
					tmp << "#{order.name}-#{order.ioos_number}"
				end
				
				tmp << order.phone
				tmp << order.address_1
				tmp << order.address_city
				tmp << order.address_state
				tmp << order.address_zipcode
				tmp << order.destination_country
				tmp << ""
				tmp << "Car key Case"
				tmp << 10
				tmp << "60"
				tmp << "gram"
				tmp << 1
				tmp << ""
				tmp << "15"
				tmp << "10"
				tmp << "2"
				tmp << "cm"
				tmp << ""
				tmp << "60"
				csv << tmp
			end
				
		end
	end
end
	def self.t_search(options)
	#	if !options.state.blank? && options.state != "ALL"
	#		objects = EpackOrder.find_by_sql("select *, (select orders.state from orders where orders.id = order_id) as order_state from epack_orders where epack_orders.state = '#{options.state}' order by order_state asc")
	#	else
	#		objects = EpackOrder.find_by_sql("select *, (select orders.state from orders where orders.id = order_id) as order_state from epack_orders  order by order_state asc")
	#	end
		objects = self.where(" 1 = 1 ")
		if !options.state.blank? && options.state != "ALL"
			
			if options.state == "CHO_DUYET"
				objects = objects.where(:state => "CHO_DUYET", :is_vnpost => false) 
			elsif options.state == "CHO_DUYET1"
				objects = objects.where(:state => "CHO_DUYET", :is_vnpost => true) 
			
			else
				objects = objects.where(:state => options.state) 
			end
		end
		
		return objects
	end
end

