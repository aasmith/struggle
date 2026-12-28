# Represents whether final scoring has begun. There is no need to say when it is
# over, as that is also the end of the game.
class FinalScoring

  fancy_accessor :active

  alias active? active

  def initialize
    self.active = false
  end

  def __value__
    active
  end

end
