module ApplicationHelper

	def link_to_add_lines(name, association, options = {})
			time = Time.now.to_i
		 fields = render(association.to_s.singularize + "_fields", :time => time, :options => options)
	
		link_to(name, '#', :class => "add_fields", :data => {:id => time,:fields => fields.gsub("\n", "")})
	end

	def link_to_add_fields(name, f, association, attribute={})
		new_object = f.object.send(association).klass.new(attribute)
		id = new_object.object_id
		fields = f.fields_for(association, new_object, :child_index => "#{id}") do |builder|
		  render(association.to_s.singularize + "_fields", :f => builder)
		end
		link_to(name, '#', :class => "add_fields", :data => {:id => id, :fields => fields.gsub("\n", "")})
	end
	def my_paginate(collection_object)
		html = "	<div class='paginate-sumary'> "
		if collection_object.size > 0
			if (collection_object.total_count / collection_object.size) < 2
				  html +=  "Hiển thị 1 - #{collection_object.size} / #{collection_object.total_count} kết quả"
			else
					html += %{ %s %d - %d / %d %s} % ["Hiển thị",
											  collection_object.offset_value + 1,
											  collection_object.offset_value + collection_object.length,
											  collection_object.total_count, "kết quả"
					]
			end
		end
		html += "</div>"
		html += "<div class='paginate'> #{paginate(collection_object)}</div>"
		 html.html_safe 
	end
	def format_vnd(number)
    # Trả về nil nếu number không hợp lệ để tránh lỗi
    	return nil unless number.is_a?(Numeric)
    
    number_to_currency(number,
      unit: "₫",
      separator: ",",
      delimiter: ".",
      precision: 0,
      format: "%n %u"
    )
  end

  def monthly_report_links
    # Xác định ngày trung tâm để tính toán
    center_date = if params[:month]
                    # Nếu đang xem một tháng cụ thể, lấy ngày đầu của tháng đó
                    Date.parse(params[:month] + "-01")
                  else
                    # Nếu không, lấy ngày hôm nay
                    Date.current
                  end

    # Tạo khoảng thời gian dựa trên logic đã thống nhất
    if params[:month]
      # Cửa sổ trượt: 9 tháng trước + tháng hiện tại + 2 tháng sau
      start_month = center_date.beginning_of_month - 9.months
      end_month = center_date.beginning_of_month + 2.months
    else
      # Mặc định: 12 tháng gần nhất trong quá khứ
      start_month = center_date.beginning_of_month - 12.months
      end_month = center_date.beginning_of_month - 1.month
    end

    # Tạo một mảng các ngày đầu tháng trong khoảng thời gian trên và sắp xếp giảm dần
    (start_month..end_month).map(&:beginning_of_month).uniq.sort.reverse
  end
  
end
