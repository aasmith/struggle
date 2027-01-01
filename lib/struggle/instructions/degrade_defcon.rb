module Instructions
  class DegradeDefcon < Instruction

    needs :defcon

    def describe
      "Lower DEFCON by 1"
    end

    def action
      defcon.degrade(1)

      CheckDefcon.new
    end
  end
end
