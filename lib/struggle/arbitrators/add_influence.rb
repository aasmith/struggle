module Arbitrators

  class AddInfluence < ChangeInfluence
    def instruction_class
      Instructions::AddInfluence
    end

    def valid_change?(move)
      instruction_class === move.instruction && super
    end
  end

end
