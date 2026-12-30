module Events
  module CardEvents

    # The USSR can no longer attempt coups or realignments in countries in Europe
    # that the US controls. This is a permission modifier, which knows about the
    # exceptions made by De Gaulle Leads France and Willy Brandt.
    #
    # Brush War also checks if this is in effect.

    class Nato < Instruction

      def action
        instructions = []

        instructions << Instructions::AddPermissionModifier.new(
          modifier_name: "Nato"
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "Nato"
        )

        instructions << Instructions::Remove.new(
          card_ref: "Nato"
        )

        instructions
      end

    end

  end
end
