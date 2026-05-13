
module CommonLib
	def deepcopy(o)
      Marshal.load(Marshal.dump(o))
    end
   def in_words(int)
		  numbers_to_name = {
			  1000000 => "million",
			  1000 => "thousand",
			  100 => "hundred",
			  90 => "ninety",
			  80 => "eighty",
			  70 => "seventy",
			  60 => "sixty",
			  50 => "fifty",
			  40 => "forty",
			  30 => "thirty",
			  20 => "twenty",
			  19=>"nineteen",
			  18=>"eighteen",
			  17=>"seventeen", 
			  16=>"sixteen",
			  15=>"fifteen",
			  14=>"fourteen",
			  13=>"thirteen",              
			  12=>"twelve",
			  11 => "eleven",
			  10 => "ten",
			  9 => "nine",
			  8 => "eight",
			  7 => "seven",
			  6 => "six",
			  5 => "five",
			  4 => "four",
			  3 => "three",
			  2 => "two",
			  1 => "one"
			}
		  str = ""
		  numbers_to_name.each do |num, name|
			if int == 0
			  return str
			elsif int.to_s.length == 1 && int/num > 0
			  return str + "#{name}"      
			elsif int < 100 && int/num > 0
			  return str + "#{name}" if int%num == 0
			  return str + "#{name} " + in_words(int%num)
			elsif int/num > 0
			  return str + in_words(int/num) + " #{name} " + in_words(int%num)
			end
		  end
	end
	def in_word2(number)
		h = {
				9 => "nine",
			  8 => "eight",
			  7 => "seven",
			  6 => "six",
			  5 => "five",
			  4 => "four",
			  3 => "three",
			  2 => "two",
			  1 => "one",
			  0 => "zero"
			  }
		h[number]
	end
	def say_number2(s_number)
	# 	xxx.yy => "yy"
		number = (s_number % 1).round(2).to_s.gsub("0.","")
		if number.length == 1
			return in_word2(number.to_i)
		else
			return in_word2(number[0].to_i) + " " + in_words(number[1].to_i)
		end
	end
   def say_number(number)
	  if number % 1 > 0
		in_words(number.to_i) + " point " + say_number2(number)
	  else
		return in_words(number)
	  end
 
   end
end
