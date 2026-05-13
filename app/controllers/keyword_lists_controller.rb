require 'ostruct' 
class KeywordListsController < ApplicationController
	def index
		unless params[:keylists].blank? 
			temp = 	params[:keylists]
			keywords   = parse_keywords(temp)
			@keylists = keywords.join(", ")
		end 
	end
    def parse_keywords(text)
      normalized = text.to_s
      					.downcase
                       .gsub("\r\n", "\n")
                       .gsub("\r", "\n")
                       .gsub("\t", " ")
                       .gsub(/[ ]+/, " ")
                       .strip

      # Split into chunks by delimiter.
      chunks = normalized.split(/relevant keyword/i)

      keywords = chunks.map { |chunk| extract_keyword_from_chunk(chunk) }
                       .map { |kw| kw.to_s.strip }
                       .reject(&:empty?)
     keywords                  
     # dedupe_keep_order(keywords)
    end

    def extract_keyword_from_chunk(chunk)
      s = chunk.to_s.strip
      return "" if s.empty?

      # Metrics start pattern: " <num> <num> $<num>"
      # Example: "phone pouch 0 0 $0.72 $0 1 3.7% 27"
      if (m = s.match(/\s\d+(?:\.\d+)?\s+\d+(?:\.\d+)?\s+\$\d+(?:\.\d+)?/))
        s[0...m.begin(0)].strip
      else
        # Fallback: if no metrics pattern is found, try to keep the whole chunk as a keyword.
        # This helps with last item or slightly different exports.
        s
      end
    end
	

end