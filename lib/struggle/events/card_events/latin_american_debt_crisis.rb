module Events
  module CardEvents

    # The USSR doubles its influence in two countries in South America, unless the
    # US discards a card worth 3 or more operations.

    class LatinAmericanDebtCrisis < Instruction

      needs :countries

      def action
        instructions = []

        double_influence = DoubleInfluence.new(
                   player: USSR,
            country_names: south_america.map(&:name),
          total_countries: 2
        )

        instructions << Arbitrators::DiscardToPrevent.new(
                 player: US,
          minimum_value: 3,
               prevents: double_influence,
                passing: "Don't discard, and let the USSR double its influence in " \
                         "two countries"
        )

        instructions << Instructions::Discard.new(
          card_ref: "LatinAmericanDebtCrisis"
        )

        instructions
      end

      def south_america
        countries.select { |c| c.in?(SouthAmerica) }
      end

      # The player chooses countries, and doubles all of their influence there. It
      # can't be done in parts, or more than once in the same country.
      #
      # Finishes early if there is nothing left to double.

      class DoubleInfluence < MoveArbitrator

        fancy_accessor :player, :country_names, :total_countries

        needs :countries

        def initialize(player:, country_names:, total_countries:)
          super

          self.player = player
          self.country_names = country_names
          self.total_countries = total_countries

          @doubled = []
        end

        def after_execute(move)
          @doubled << move.instruction.country_name

          complete if @doubled.size == total_countries
        end

        def complete?
          super || country_names.none? { |name| doubleable?(name) }
        end

        def accepts?(move)
          Instructions::AddInfluence === move.instruction &&
            correct_player?(move) &&
            move.instruction.influence == player &&
            doubleable?(move.instruction.country_name) &&
            whole_amount?(move) &&
            doubles_influence?(move)
        end

        def enough_left_for?(moves)
          @doubled.size + moves.size <= total_countries
        end

        def question
          "Double your influence in a country (%s left)" %
            (total_countries - @doubled.size)
        end

        def possible_instructions
          country_names.map do |name|
            Instructions::AddInfluence.new(
                 influence: player,
                    amount: countries.find(name).influence(player),
              country_name: name
            )
          end
        end

        def doubleable?(country_name)
          country_names.include?(country_name) &&
            !@doubled.include?(country_name) &&
            countries.find(country_name).presence?(player)
        end

        def doubles_influence?(move)
          country = countries.find(move.instruction.country_name)

          move.instruction.amount == country.influence(player)
        end

      end

    end

  end
end
