module Arbitrators

  class AddInfluence < ChangeInfluence
    def question
      "Add influence (%s)" % describe_what_is_left
    end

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
