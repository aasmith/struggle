# Changes the die roll of a player in a realignment. Both players roll, so this
# applies no matter who is attempting it.

class RealignmentModifier

  attr_reader :amount

  def initialize(amount:)
    @amount = amount
  end

end
