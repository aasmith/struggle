module Instructions
  class SetDefcon < Instruction

    fancy_accessor :amount

    needs :defcon

    def initialize(amount:)
      super

      self.amount = amount
    end

    def describe
      "Set DEFCON to %s" % amount
    end

    def action
      defcon.set(amount)

      CheckDefcon.new
    end
  end
end
