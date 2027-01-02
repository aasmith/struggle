module Instructions
  class DegradeDefcon < Instruction

    include ChangesDefcon

    needs :defcon

    def describe
      "Lower DEFCON by 1"
    end

    def action
      change_defcon { defcon.degrade(1) }

      CheckDefcon.new
    end
  end
end
