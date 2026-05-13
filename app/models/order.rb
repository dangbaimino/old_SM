class Order < ActiveRecord::Base
	
	has_many :epack_orders, as: :packable, foreign_key: 'order_id', foreign_type: 'pack_type'

	has_many :order_lines, dependent: :destroy
	accepts_nested_attributes_for :order_lines, reject_if: :all_blank, allow_destroy: true

	before_create :set_default_date_parts

	before_save :update_order_at
	STATUSES = {
    
    "Chờ duyệt"   => :CHO_DUYET,
    "Mới tạo"    => :MOI_TAO,
    "Đang xử lý"  => :DANG_XU_LY,
    "Đã xử lý"    => :DA_XU_LY,
    "Hủy"         => :HUY
  }

 QUICKORDERS = ["SHOPEE", "SHOPEE2", "SHOPEE6", "TIKTOK", "GIANG", "THUHA", "KHANHLINH", "HUYENTRANG", "MINHTRANG", "MINHTAM"]
  SOURCES  = {

    "Etsy"   => "ETSY",
    "SHOPEE" => "SHOPEE",
    "SHOPEE2"     => "SHOPEE2",
    "SHOPEE 6" => "SHOPEE6",
    "TIKTOK" => "TIKTOK",
    "Khánh Linh" => "KHANHLINH",
    "Giang" => "GIANG",
    "Huyền Trang" => "HUYENTRANG",
    "Minh Tâm" => "MINHTAM",
    "Minh Trang" => "MINHTRANG",
    "Thu Hà" => "THUHA",
    "Cá nhân"    => "CA_NHAN",
    "PAGE"     => "PAGE"
  }

  PROCESS_STATES ={
  	"MOI_TAO" => "Mới tạo",
  	"DANG_CHUAN_BI" => "Đang chuẩn bị",
  	"DANG_LAM" => "Đang Làm",
		"DA_LAM" => "Hoàn thành"
  } 
  
  DATE_RANGES = {
    'Hôm nay'    => -> { Time.zone.now.all_day },
    'Hôm qua'    => -> { 1.day.ago.all_day },
    'Tuần này'   => -> { Time.zone.now.all_week },
    'Tuần trước' => -> { 1.week.ago.all_week },
    'Tháng này'  => -> { Time.zone.now.all_month }
  }

def self.to_csv(options={})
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
				order = Order.find(v_id)
				tmp << ""
				tmp << "#{order.id}-#{order.name.strip}"
				tmp << 10
				tmp << "Ha Noi"
				tmp << "2"
				tmp << ""
				tmp << "Car key case"
				tmp << ""
				tmp << "1"
				tmp << order.name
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

def recent?
  self.created_at <= 3.days.ago
end
def add_product_quantity
	order_lines.each do |ol|
		product = ol.product
		unless ol.quantity.blank?
			product.quantity ||= 0
			product.quantity += ol.quantity
			product.save
		end	
	end
end

def update_product_quantity
	order_lines.each do |ol|
		product = ol.product
		unless ol.quantity.blank?
			product.quantity = 0 if product.quantity.blank?
  		product.quantity -= ol.quantity
  		product.quantity = 0 if product.quantity <= 0
  		product.save
			
		end	
		
	end
end
	def epack_order
		return EpackOrder.where(:order_id => self.id, :pack_type => "Order").first
	end
  def create_epack
	
	if self.is_vnpost == true
		tmp = true
	else
		tmp = false
	end
	v_epack_order = EpackOrder.create(:order_id => self.id, :state => "CHO_DUYET", :pack_type => "Order", :is_vnpost => tmp) if epack_order.blank?
	v_epack_order
  end
def order_vcontent
	group_codes = {} 
	order_lines.each do |ol|
		gc = ol.product.product_group.name
		 if group_codes[gc].blank?
			group_codes[gc]= ol.quantity
		 else
			group_codes[gc] += ol.quantity
		 end
		 
	end	

	return 	"<div class='break'>" + group_codes.keys.join("</div><div class='break'> ")	+ "</div>"
				
  end
  def order_vquantity
	group_codes = {} 
	order_lines.each do |ol|
		gc = ol.product.product_group.name
		 if group_codes[gc].blank?
			group_codes[gc]= ol.quantity
		 else
			group_codes[gc] += ol.quantity
		 end
		 
	end	
	
	return 	"<div class='break'>" + group_codes.values.join("</div><div class='break'> ")	+ "</div>"
				
  end
  def order_vunit
	group_codes = {} 
	order_lines.each do |ol|
		gc = ol.product.product_group.code
		 if group_codes[gc].blank?
			group_codes[gc]= ol.quantity
		 else
			group_codes[gc] += ol.quantity
		 end
		 
	end	
	product_codes = []
		 group_codes.each do |k,v|
			gc = GroupType.find_by_code(k)
			product_codes << "#{ gc.blank? ? k : gc.unit}" 
		 end
	return 	"<div class='break'>" + product_codes.join("</div><div class='break'> ")	+ "</div>"
				
  end
  #  (#{v}) - #{(gc.cost * v).to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1.').reverse} VND
  def order_vcost
	group_codes = {} 
	order_lines.each do |ol|
		gc = ol.product.product_group.code
		 if group_codes[gc].blank?
			group_codes[gc]= ol.quantity
		 else
			group_codes[gc] += ol.quantity
		 end
		 
	end	
	product_codes = []
		 group_codes.each do |k,v|
			gc = GroupType.find_by_code(k)
			product_codes << "#{ gc.blank? ? k : ((gc.cost * v * 1000).to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1.').reverse)} VND" 
		 end
	
	return 	"<div class='break'>" + product_codes.join("</div><div class='break'> ")	+ "</div>"
  end
def s_pay_date

		if pay_date.blank?
			tmp = nil
		else
					tmp = pay_date.strftime("%d/%m/%Y")
		end
		tmp
	end
	def  s_process_id
		return nil if process_id.blank?
		return  "THU" if process_id  == 3
		return  "THANH" if process_id  == 4
	end
	def s_process_id=(attr="")
		if !attr.blank?
			if attr == "THU"
				self.process_id =  3	
			elsif attr == "THANH"
				self.process_id =  4
			end
		else
				self.process_id =  nil
		end
	end
	def s_pay_date=(attr="")
		unless attr.blank?
			self.pay_date = Time.parse(attr).advance(:hours => 8)
			self.pay_day = self.pay_date.mday
			self.pay_month = self.pay_date.month
			self.pay_year = self.pay_date.year			
			fund = Fund.where(:status => "THEM", :order_id => id).first
			unless fund.blank?
				fund.fund_date = self.pay_date
				fund.year = fund.fund_date.year
				fund.month = fund.fund_date.month
				fund.day = fund.fund_date.mday
				fund.save
			end
		end
	end
def self.daily_statistic(options)
		daily_order_statistic = {:current => [], :pre => []}
		daily_total_statistic = {:current => [], :pre => []}	 
		month = options[:month]
		year = options[:year]
		time = Time.new(year, month)
		pre_time = time.advance(:months => -1)
		(1..31).each do |day|
			current_orders = Order.where(:month => time.month, :year => time.year, :day => day)	
			pre_orders = Order.where(:month => pre_time.month, :year => pre_time.year, :day => day)	
			
			daily_order_statistic[:current] << current_orders.count
			daily_order_statistic[:pre] << pre_orders.count
			tmp_order_price = 0			
			current_orders.each do |order|
				tmp_order_price += order.sell_price
			end			
			daily_total_statistic[:current] << tmp_order_price

			tmp_order_price = 0			
			pre_orders.each do |order|
				tmp_order_price += order.sell_price
			end			
			daily_total_statistic[:pre] << tmp_order_price
		end
		{:daily_order_statistic => daily_order_statistic, :daily_total_statistic => daily_total_statistic }	
	end


	def order_count

if phone.blank?
			1
		else
		Order.where(:phone => phone).count
		end
	end

	def wrong_phone
		if phone.blank?	

			return true
		else
			if phone.start_with?("09") && phone.size != 10
				return false
			elsif phone.start_with?("01") && phone.size != 11
				return false
			else
				return true
			end	
		end
	end
	def self.report_search(options)
		v_objects = Order.where(" 1 = 1 ")
unless options[:process_id].blank?
	if options[:process_id] == "NULL"
			v_objects = v_objects.where(:process_id => nil)

	else
			v_objects = v_objects.where(:process_id => options[:process_id])

	end
	
end		
unless options[:year].blank? 
			v_objects = v_objects.where(:year => options[:year])
		end
		unless options[:month].blank? 
			v_objects = v_objects.where(:month => options[:month])
		end
		unless options[:source].blank? 
			v_objects = v_objects.where(:source => options[:source])
		end
		unless options[:pay_year].blank? 
			v_objects = v_objects.where(:pay_year => options[:pay_year])
		end
		unless options[:pay_month].blank? 
			v_objects = v_objects.where(:pay_month => options[:pay_month])
		end
		unless options[:type].blank? 
			if options[:type] == "PRE_MONTH"
				v_objects = v_objects.where(" month <> pay_month ")
			elsif options[:type] == "CURRENT_MONTH"
				v_objects = v_objects.where(" month = pay_month ")
			elsif options[:type] == "NON_PAY"
				v_objects = v_objects.where(" pay_date is NULL ")
			end
		end
		v_objects

	end
def self.t_search(options)
		objects = Order.where(" 1 = 1" )
		objects = objects.where(:state => options.state) if !options.state.blank? && options.state != "ALL"
			objects = objects.where(:process_state => options.process_state) if !options.process_state.blank?
objects = objects.where(" tracking_id like '%#{options.tracking_id}' ") unless options.tracking_id.blank?
objects = objects.where(:packing_id => options.packing_id) unless options.packing_id.blank?
#	objects = Order.where(" 1 = 1 ")
	objects = objects.where("name like '#{options.name.strip}%'") unless options.name.blank?
	objects = objects.where(:id => options.order_id) unless options.order_id.blank?
	objects = objects.where("code like '#{options.code.strip}%'") unless options.code.blank?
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
	unless options.phone.blank?		
		search_phone = options.phone.delete(" ").delete(".").delete("(").delete(")").delete(",")
		objects = objects.where("phone like '#{search_phone}%'") unless search_phone.blank?
	end
	unless options.source.blank?		
			objects = objects.where(:source => options.source)
		end
	#unless options.tracking_id.blank?		
	#	objects = objects.where(:tracking_id => options.tracking_id.strip)
	#end
	return objects
end
def s_working_product
		tmp = ""
		product_items = ProductItem.where(:order_id => id)
		product_items.each do |ol|
			v_product = Product.where(:id => ol.product_id).first
			unless v_product.blank?
				if ol.status == true
					v_color = "blue"	
				else
					v_color = "Wheat"	
				end
				tmp += "<div style='padding: 2px 1px;width: 98px;background-color: #{v_color}; float: left;'><span style='font-weight: bold'> #{v_product.code}</div>"
			end
		end
		tmp
	end
	def update_order_at
		
		if !phone.blank?
			tmp_phone = phone.delete(" ").delete(".").delete("(").delete(")").delete(",")
			self.phone = tmp_phone
			if id.blank?
					tmp_orders = Order.where(:phone => tmp_phone)
			else
					tmp_orders = Order.where(:phone => tmp_phone).where(" id > ?", id)
			end
			if tmp_orders.blank?
				self.reorder = false	
			else
				self.reorder = true
			end	
		else
			self.reorder = false		
	
	end	
if is_vnpost == true
	 self.address = address.gsub("font-size: 12px;","font-size: 20px;")
	 end
	end
	def self.statistic(options)
		tmp = {:order_count => 0, :product_count => 0, :order_price => 0, :product_price => 0, :sources => {}, :pay_for => {}, :works => {}, :group_patterns => {}}		
		month = options[:month]
		year = options[:year]
		orders = Order.where(:month => month, :year => year).where(" state <> 'HUY' ")
		non_pay = 0	
		orders.each do |order|
			tmp[:order_count] +=1
			order.order_lines.each do |ol|
				if tmp[:group_patterns][ol.group_pattern_id].blank? 
					tmp[:group_patterns][ol.group_pattern_id] = {:quantity => 0, :sell_price => 0}
				end
				tmp[:group_patterns][ol.group_pattern_id][:quantity] += ol.quantity unless ol.quantity.blank?
				tmp[:group_patterns][ol.group_pattern_id][:sell_price] += ol.quantity * ol.sell_price if !ol.quantity.blank? && !ol.sell_price.blank?
			end
			if order.pay_date.blank?
				non_pay += order.sell_price
			end
				if tmp[:works][order.process_id].blank?
					tmp[:works][order.process_id] = {} #[:total] = order.sell_price
					tmp[:works][order.process_id][:order] = 1
					tmp[:works][order.process_id][:total] = order.sell_price
	
			if order.state == "CHO_DUYET"
						tmp[:works][order.process_id][:working] = order.sell_price
						tmp[:works][order.process_id][:finished] = 0
					else
						tmp[:works][order.process_id][:finished] = order.sell_price
						tmp[:works][order.process_id][:working] = 0

					end
				else
tmp[:works][order.process_id][:order] += 1			
		tmp[:works][order.process_id][:total] += order.sell_price
					if order.state == "CHO_DUYET"
						tmp[:works][order.process_id][:working] += order.sell_price
					else
						tmp[:works][order.process_id][:finished] += order.sell_price
					end
				end
			tmp[:order_price] += order.sell_price
			tmp[:product_price] += order.base_price				
			tmp[:product_count] += order.o_quantity
			v_pay_for = order.pay_for
			v_pay_for = "NONE" if v_pay_for.blank?
if tmp[:pay_for][v_pay_for].blank?
				tmp[:pay_for][v_pay_for] =  order.sell_price
			else
				tmp[:pay_for][v_pay_for] +=  order.sell_price
			end			
if tmp[:sources][order.source].blank?
				tmp[:sources][order.source] = {:order_count => 1, :product_count => order.o_quantity, :order_price => order.sell_price, :product_price => order.base_price}
			else
				tmp[:sources][order.source][:order_count] +=1
				tmp[:sources][order.source][:order_price] += order.sell_price
				tmp[:sources][order.source][:product_price] += order.base_price				
				tmp[:sources][order.source][:product_count] += order.o_quantity
			end
		end

	
		t = Time.new(year, month).advance(:days => 2)
		pre_time = t.advance(:months => -1)
		pre_month = pre_time.month
		pre_year = pre_time.year

		non_pre_month = 0
		pre_orders = Order.where(:month => pre_month, :year => pre_year, :pay_date => nil)
		pre_orders.each do |po|
			non_pre_month +=  po.sell_price
		end

		tmp[:non_pre_month] = non_pre_month

		pay_orders = Order.where(:pay_month => month, :pay_year => year).all
		other_pay = 0
		current_pay = 0
		pay_orders.each do |p_order|
			if p_order.month != p_order.pay_month
				other_pay += p_order.sell_price
			else
				current_pay += p_order.sell_price
			end
		end
		
		total_pay = 0
		funds = Fund.where(:month => month, :year => year, :status => "BOT")
		funds.each do |f|
			total_pay += f.value
		end
		tmp[:total_pay] = total_pay

		tmp[:non_pay] = non_pay
		tmp[:current_pay] = current_pay
		tmp[:other_pay] = other_pay
		tmp			
	end
def s_ordered_at

	if ordered_at.blank?
		tmp = Time.now.strftime("%d/%m/%Y")
	else
				tmp = ordered_at.strftime("%d/%m/%Y")
	end
	tmp
end
	def s_ordered_at=(tmp_attr="")

unless tmp_attr.blank?
				self.ordered_at = Time.parse(tmp_attr).advance(:hours => 7)
	end	
end
	def sell_price
		v_sell_price = 0
		order_lines.each do |ol|
			v_sell_price += ol.quantity * ol.sell_price if !ol.quantity.blank? && !ol.sell_price.blank?
		end
		v_sell_price
	end
def	 o_quantity
		tmp = 0
		order_lines.each do |ol|
			tmp += ol.quantity if !ol.quantity.blank?
		end
		tmp
	end	
	def base_price
		v_base_price = 0
		order_lines.each do |ol|
			v_product = Product.where(:id => ol.product_id).first
			unless v_product.blank?
				v_group_pattern = GroupPattern.where(:id => v_product.group_pattern_id).first
				unless v_group_pattern.blank?	
					v_base_price += ol.quantity * v_group_pattern.base_price if !ol.quantity.blank? && !v_group_pattern.base_price.blank?
				end
			end
		end

		v_base_price
	end
	def s_product
		tmp = ""
		order_lines.each do |ol|
			v_product = Product.where(:id => ol.product_id).first
			unless v_product.blank?
				tmp += "<div style='width: 140px; float: left;'><span style='font-weight: bold'> #{v_product.code}</span>: #{ol.quantity}; </div>"
			end

		end
		tmp
	end

	private

  # 2. Định nghĩa phương thức mà callback sẽ gọi
  def set_default_date_parts
   
   	self.process_state = "MOI_TAO"
		now = Time.current
		self.year ||= now.year
		self.month ||= now.month
		self.day ||= now.day
  end

end

