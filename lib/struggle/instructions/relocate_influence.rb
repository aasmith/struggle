module Instructions

  # Moves influence from one country to another.

  class RelocateInfluence < Instruction

    fancy_accessor :influence, :amount, :from, :to

    def initialize(influence:, amount:, from:, to:)
      super

      self.influence = influence
      self.amount = amount
      self.from = from
      self.to = to
    end

    def describe
      "Move %s influence from %s to %s" % [amount, from, to]
    end

    def action
      [
        RemoveInfluence.new(
             influence: influence,
                amount: amount,
          country_name: from
        ),
        AddInfluence.new(
             influence: influence,
                amount: amount,
          country_name: to
        )
      ]
    end

  end
end
