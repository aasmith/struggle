module Instructions
  class DegradeDefcon < Instruction

    needs :defcon

    def action
      defcon.degrade(1)

      CheckDefcon.new
    end
  end
end
