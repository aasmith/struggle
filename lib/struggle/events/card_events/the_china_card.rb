module Events
  module CardEvents

    # The China Card can't be played for an event, so this does nothing. Its
    # bonus for playing in Asia is in Card#ops_counter.

    class TheChinaCard < Instruction

      def action
        []
      end

    end

  end
end
