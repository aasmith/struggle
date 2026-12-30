
class Stack
  def initialize
    @items = []
  end

  def push(*items)
    @items.unshift(*items)
  end

  def pop
    @items.shift
  end

  def peek
    @items.first
  end

  def clear
    @items.clear
  end
end

