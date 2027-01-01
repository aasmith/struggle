module Arbitrators

  class AddInfluence < ChangeInfluence
    def describe_passing
      "Stop adding influence"
    end

    def instruction_class
      Instructions::AddInfluence
    end

    def valid_change?(move)
      instruction_class === move.instruction && super
    end
  end

end
