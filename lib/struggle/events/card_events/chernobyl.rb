module Events
  module CardEvents

    # The US chooses a region, where the USSR can't use operations to place
    # influence for the rest of the turn.

    class Chernobyl < Instruction

      def action
        instructions = []

        instructions << Arbitrators::RegionChoice.new(
                      player: US,
          region_instruction: DesignateRegion
        )

        instructions << Instructions::Remove.new(
          card_ref: "Chernobyl"
        )

        instructions
      end

      class DesignateRegion < Instruction

        fancy_accessor :region_name

        def initialize(region_name:)
          super

          self.region_name = region_name
        end

        def describe
          "Choose %s" % region_name
        end

        def action
          log "%s is designated for Chernobyl." % region_name

          Instructions::PlaceInEffectThisTurn.new(
            card_ref: "Chernobyl",
              player: USSR,
            modifier: InfluenceRestriction.new(region_name: region_name)
          )
        end

      end

    end

  end
end
