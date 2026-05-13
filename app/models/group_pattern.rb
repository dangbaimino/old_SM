class GroupPattern < ActiveRecord::Base
  	has_many :products
	has_one_attached :image
	
	def self.update_et_post
		gps = GroupPattern.all
		gps.each do |gp|
			et_posts = EtPost.where(:group_pattern_id => gp.id)
			gp.et_post_count = et_posts.size
			gp.save
		end
	end
	
	def self.t_search(search)
		objects = self.where(:state => "HOAN_THANH")
		objects = objects.where("code like '#{search.code.strip}%' ") unless search.code.blank?
		objects
	end
	def images
		tmp = []
		group_pattern_images.each do |gpm|
			tmp << gpm.attachment.url(:original)
		end
		tmp
	end
	
	def image_colors
		if code == "BD046"
			tmp = {}
		else
			tmp = []
		end
		
		v_match = code.match(/^\dX|\dx/)
		if v_match.blank?
			m_code = code.split(/\d/).first
		else
			v_code = code.gsub(v_match.to_s, "")
			m_code = "#{v_match}#{v_code.split(/\d/).first}"
		end
		
		folder_code = code
		v_url = "/home/ducpm/Work/my_app/public/Images/#{m_code}"
		
		if  File.directory?("#{v_url}") #&& File.directory?("#{v_url}")
			v_entries = Dir.entries("#{v_url}")
			v_entries.each do |ve|
				if ve.split("_").first == code
					# product color
					v_color = ve.split("_").last
					if code == "BD046"
						# product mode
						v_mode = ve.split("_")[1]
						if tmp[v_mode].blank?
							tmp[v_mode] = []
						end
						tmp[v_mode] << v_color
					else
						tmp << v_color
					end	
				end
			end
		end
		tmp
	end
end

