class Guard

  extend Injectable

  needs :engine

  attr_accessor :move

  def initialize(move)
    self.move = move
  end

  def player
    move.instruction.player
  end

  def card_ref
    move.instruction.card_ref
  end

  def allows?
    raise NotImplementedError
  end

  # Would the player be allowed to make this move next? It could be prevented by
  # an event that is in effect, such as NATO.

  def permitted?(instruction)
    engine.permitted? Move.new(player: player, instruction: instruction)
  end

end
