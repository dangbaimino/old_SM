class MOrderOnWinsController < ApplicationController
	layout 'application'
	before_action :require_order_manager

	def index
		all_orders = Order.where(:state => "CHO_DUYET").order("id desc")
		order_type = params[:order_type]
		
		@status_counts = {
					'ALL' => Order.where(state: 'CHO_DUYET').count,
					'Đơn mới' => Order.where(state: 'CHO_DUYET', process_state: 'MOI_TAO').count,
		         	'Chuẩn bị' => Order.where(state: 'CHO_DUYET', process_state: 'DANG_CHUAN_BI').count,		
		         	'Đang làm' => Order.where(state: 'CHO_DUYET', process_state: 'DANG_LAM').count,
		         	'Hoàn thành' => Order.where(state: 'CHO_DUYET', process_state: 'DA_LAM').count,	
		         	'Khẩn cấp' => Order.where(state: 'CHO_DUYET', created_at: 4.days.ago.all_day).count,	
		         	'SHOPEE' => Order.where(state: 'CHO_DUYET', source: ['SHOPEE', 'SHOPEE2', 'SHOPEE6']).count,

					'Chìa khóa' => OrderLine.joins(:order, :product)
		         			.where(orders: { state: 'CHO_DUYET' })
		         			.where("products.code LIKE 'BD046%'").sum(:quantity),
		         	'Dây ĐH' => OrderLine.joins(:order, :product)
		         			.where(orders: { state: 'CHO_DUYET' })
		         			.where("products.code LIKE 'DH%'").sum(:quantity),
		         	'Ví' => OrderLine.joins(:order, :product)
		         			.where(orders: { state: 'CHO_DUYET' })
		         			.where("products.code LIKE 'VN%'").sum(:quantity),		
		         	'Ép chìa' => OrderLine.joins(:order, :product)
		         			.where(orders: { state: 'CHO_DUYET', process_state: 'MOI_TAO' })
		         			.where("products.code LIKE 'BD046%'")
		         			.sum(:quantity),
		         	'Vuốt chữ' => OrderLine.joins(:order, :product)
		         			.where(orders: { state: 'CHO_DUYET', process_state: 'MOI_TAO' })
		         			.where("products.code LIKE 'MK010%'")
		         			.sum(:quantity),
		         			
		   }

		@orders = Order.where(state: 'CHO_DUYET').order(" created_at desc").all
		if params[:search_state].present?
			@orders = @orders.where(process_state: params[:search_state])
		end	
		if params[:order_type].present?
			order_type = params[:order_type]
			if order_type == "KHANCAP"
				@orders = @orders.where(created_at: 4.days.ago.all_day)
			elsif order_type == "SHOPEE"
				@orders = @orders.where(source: Order::QUICKORDERS)
			elsif order_type == "BD046"	
				@orders = @orders.joins(order_lines: :product).where("products.code LIKE ?", "BD046%").distinct
			elsif order_type == "DONGHO"
				@orders = @orders.joins(order_lines: :product).where("products.code LIKE ?", "DH%").distinct
			elsif order_type == "WALLET"
				@orders = @orders.joins(order_lines: :product).where("products.code LIKE 'VM%' OR products.code LIKE 'VN%'").distinct
			elsif order_type == "PR_BD046"		
				@orders = @orders.where(process_state: 'MOI_TAO').joins(order_lines: :product).where("products.code LIKE ?", "BD046%").distinct
			elsif order_type == "PR_MK010"	
				@orders = @orders.where(process_state: 'MOI_TAO').joins(order_lines: :product).where("products.code LIKE ?", "MK010%").distinct
			end	
		end	
	end
	
	
	def next_process_state
		order = Order.find(params[:id])
		if order.process_state != nil && order.process_state == "MOI_TAO"
			order.process_state = "DANG_CHUAN_BI"
		elsif order.process_state != nil && order.process_state == "DANG_CHUAN_BI"
			order.process_state = "DANG_LAM"	
		elsif order.process_state != nil && order.process_state == "DANG_LAM"
			order.process_state = "DA_LAM"
				
		end		
		order.save
		redirect_to m_order_on_wins_url(:search_state => params[:search_state], :order_type => params[:order_type] , :anchor => params[:div_id])
	end

 def new_note
    @order = Order.find(params[:id])
    
  end

  # Action để xử lý việc lưu ghi chú
  def create_note
     @order = Order.find(params[:id])
    new_note_content = params.require(:order).permit(:note)[:note]

    if new_note_content.present?
      # Lấy các ghi chú cũ, nếu có thì thêm dấu xuống dòng
      current_notes = @order.note.present? ? @order.note + "\n\n" : ""
      
      # Tạo ghi chú mới với thông tin người dùng và thời gian
      #new_entry = "--- Ghi chú lúc #{Time.current.strftime('%d/%m/%Y %H:%M')} bởi #{current_user.login} ---\n#{new_note_content}"
      
      # Nối ghi chú mới vào và cập nhật
      @order.update(note: current_notes + new_note_content)
    end

    # Redirect lại trang chi tiết đơn hàng. Turbo sẽ tự động cập nhật frame.
    redirect_to @order
  end

	#def create_note
	#	order = Order.find(params[:id])
	#	note = params[:note]
	#	if !note.blank?
	#		if order.note.blank?
	#			order.note = note
	#		else
	#			order.note += "<br>" + note
	#		end	
	#		order.save
	#	end	
	#	redirect_to m_order_on_wins_url(:search_state => params[:search_state], :anchor => "order_#{order.id}")
	#end

end
