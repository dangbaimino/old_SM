require 'ostruct' 
class EpackOrdersController < ApplicationController
	layout 'application'
		before_action :require_admin
	def index
		search_params = params.fetch(:search, {}).permit(:state)
		@search = OpenStruct.new(search_params)
		@epack_orders = EpackOrder.all
		@search.state = "CHO_DUYET" if @search.state.blank?
		if @search.state == "CHO_DUYET"
			@epack_orders = @epack_orders.where(:state => "CHO_DUYET" ,:is_vnpost => false)
		elsif @search.state == "CHO_DUYET1"
				@epack_orders = @epack_orders.where(:state => "CHO_DUYET" ,:is_vnpost => true)	
		else		
			@epack_orders = @epack_orders.where(:state => @search.state)
		end
		@epack_orders = @epack_orders.page(params[:page]).per(150)
		@status_counts = {
				'Chờ duyệt US' => EpackOrder.where(:state => "CHO_DUYET" ,:is_vnpost => false).count,
				'Chờ duyệt SG' => EpackOrder.where(:state => "CHO_DUYET" ,:is_vnpost => true).count,
				'Cần xử lý' => EpackOrder.where(:state => "MOI_TAO" ).count,
				'Đang xử lý' => EpackOrder.where(:state => "DANG_XU_LY" ).count,
				'Đã xử lý' => EpackOrder.where(:state => "DA_XU_LY" ).count
						}
	end

	def	next
		order = EpackOrder.find(params[:id])
		pre_state = order.state
		if order.state == "CHO_DUYET"
			order.state = "MOI_TAO"
		elsif order.state == "MOI_TAO"
			order.state = "DANG_XU_LY"
		elsif order.state == "DANG_XU_LY"
			order.state = "DA_XU_LY"
		end
		order.save
		redirect_to epack_orders_url(:state => pre_state)	
	end	

	
	 def import
		state = params[:state]
		
		if params[:commit] == "Import ISO"

			#workbook = RubyXL::Parser.parse(params[:file])
		 # worksheet = workbook[0]
		 # fls = ""
		 # worksheet.each_with_index do |row, index|
		  #  next if index == 0 || index == 1
		  # pack_code = row[1]&.value
		 #   fls += "#{index}: #{pack_code}"
			
		  #end

		#	flash[:notice] = "Cập nhật giá thành công #{ fls}"
			
			EpackOrder.import(params[:file])
			flash[:notice] = "Cập nhật ISO tracking thành công!"
		elsif  params[:commit] == "Import SG"


		#	workbook = RubyXL::Parser.parse(params[:file])
		 # worksheet = workbook[0]
		#  fls = ""
		#  worksheet.each_with_index do |row, index|
		 #   next if index == 0 || index == 1
		 #   pack_code = row[2]&.value
		#    fls += "#{index}: #{pack_code}"
			
		 # end

			#flash[:notice] = "Cập nhật giá thành công #{ fls}"


			EpackOrder.import_sg(params[:file])
			flash[:notice] = "Cập nhật SG tracking thành công!"
		elsif  params[:commit] == "Import Price SG"

			
			EpackOrder.import_price(params[:file])
			flash[:notice] = "Cập nhật giá thành công!"
			
		end
		redirect_to epack_orders_url(:state => state)
	
end
	def	previous
		order = EpackOrder.find(params[:id])
		pre_state = order.state
		if order.state == "MOI_TAO"
			order.state = "CHO_DUYET"
		elsif order.state == "DANG_XU_LY"
			order.state = "MOI_TAO"
		elsif order.state == "DA_XU_LY"
			order.state = "DANG_XU_LY"
		end
		order.save
		redirect_to epack_orders_url(:state => pre_state)	
	end	


	
end
