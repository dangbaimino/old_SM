class HornPacking < ActiveRecord::Base

	def shipping_fee
		horn_orders = HornOrder.where(:horn_packing_id => id ).all
		total_fee = 0
		horn_orders.each do |ho|
			total_fee += ho.shipping_fee if !ho.shipping_fee.blank?
		end
		total_fee
	end

	def base_price
		horn_orders = HornOrder.where(:horn_packing_id => id ).all
		total_fee = 0
		horn_orders.each do |ho|
			total_fee += ho.base_price if !ho.base_price.blank?
		end
		total_fee
	end
end