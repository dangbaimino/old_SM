class GroupPatternsController < ApplicationController
	layout 'application'
before_action :require_admin
	def index
		@search = Search.new
		@search.code = params[:code]	unless params[:code].blank?
		@group_patterns = GroupPattern.t_search(@search).order("code desc").page(params[:page]).per(25)
	end
	def update_code
		@group_pattern = GroupPattern.find(params[:id])
		redirect_to group_patterns_url(:code => @group_pattern.code.slice(0,2))
	end
	def edit
		@group_pattern = GroupPattern.find(params[:id])
	end
	def new
		@group_pattern = GroupPattern.new
	end
	def create
		@group_pattern = GroupPattern.new(group_pattern_params)
		@group_pattern.code = @group_pattern.code.strip unless @group_pattern.code.blank?    
		@group_pattern.state = "HOAN_THANH"
		if @group_pattern.save
			
			flash[:notice] = "Tạo mới mẫu thành công!"
			if params.has_key?("CONTINUTE")
				redirect_to new_group_pattern_url
			else
				redirect_to group_patterns_url
			end
		else
			render :action => :new
		end
	end
	def update
		@group_pattern = GroupPattern.find(params[:id])
		 respond_to do |format|
		      if @group_pattern.update(group_pattern_params)
		        # Khi thành công, render lại trang index hoặc chính partial của object
		        # Turbo sẽ tự động cập nhật frame tương ứng
		        format.html { redirect_to group_patterns_path, notice: "Cập nhật thành công." }
		      else
		        # Khi thất bại, render lại form edit với lỗi
		        format.html { render :edit, status: :unprocessable_entity }
		      end
	    end
	end
	def destroy
		group_pattern = GroupPattern.find(params[:id])
		code = group_pattern.code.slice(0,3)
		product_parterns = ProductPartern.where(:group_pattern_id => params[:id])
		product_parterns.each do |p|
			p.destroy
		end
		group_pattern.destroy
		redirect_to group_patterns_url(:code => code)
	end
 
	def show
		@group_pattern = GroupPattern.find(params[:id])
	end
private
     def group_pattern_params
      params.require(:group_pattern).permit(:name, :image, :group_type_code, :sell_price, :fixed_price, :auction_price, :title, :working_price, 
      :group_size, :state, :code, :base_price, :techniques)
    end

end
