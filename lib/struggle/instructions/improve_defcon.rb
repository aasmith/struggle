module Instructions
  class ImproveDefcon < Instruction

    include ChangesDefcon

    fancy_accessor :amount

    needs :defcon

    def initialize(amount:)
      super

      self.amount = amount
    end

    def describe
      "Raise DEFCON by %s" % amount
    end

    def action
      change_defcon { defcon.improve(amount) }
    end
  end
end
