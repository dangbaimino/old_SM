module Search
  class Search
    attr_reader :conditions

    def initialize(c = {}, prefix=nil)
      @prefix = prefix
      @conditions = c
      @conditions ||={}
      @conditions = Search.reject_start_prefix(@conditions, @prefix) unless @prefix.blank?
    end


    def method_missing(m, *args)
      text = m.to_s
      if text[-1, 1] == "=" # If key ends with = set a value
        @conditions[text.chop.to_sym] = args[0] # Strip = from key
      else # Otherwise...
        @conditions[text.to_sym] # ...just return the key value
      end

    end

    def conditions=(value)
      case value
        when Hash
          @conditions = @conditions.merge(value)
      end
    end

    def active_conditions

    end
    def search_conditions
      tmp = {}
      conditions.each do |k,v|
        tmp[k] = v unless v.blank?
      end
       tmp
    end
  end

  class Condition
    def initialize(c = {})
      c ||={}
      @conditions = c[:conditions]
      @conditions ||={}
    end

    def method_missing(m, *args)
      text = m.to_s
      if text[-1, 1] == "=" # If key ends with = set a value
        @conditions[text.chop.to_sym] = args[0] # Strip = from key
      else # Otherwise...
        @conditions[m] # ...just return the key value
      end
    end

    def conditions
      return {} if @conditions.nil?
      @conditions
    end

    def conditions=(value)
      case value
        when Hash
          @conditions = @conditions.merge(value)
      end
    end

    def remove_conditions
      @conditions ={}
    end
  end
end
