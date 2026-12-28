module Arbitrators

  class AddInfluence < ChangeInfluence
    def valid_change?(move)
      Instructions::AddInfluence === move.instruction && super
    end
  end

end
