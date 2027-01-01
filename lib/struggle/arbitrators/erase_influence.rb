module Arbitrators

  # The player chooses countries, and removes all of the influence that a
  # superpower has there. It can't be done in parts.
  #
  # Finishes early if there is nothing left to remove from any of the countries.

  class EraseInfluence < MoveArbitrator

    fancy_accessor :player, :influence, :country_names, :total_countries

    needs :countries

    def initialize(player:, influence:, country_names:, total_countries:)
      super

      self.player = player
      self.influence = influence
      self.country_names = country_names
      self.total_countries = total_countries

      @remaining_countries = total_countries
    end

    def after_execute(move)
      @remaining_countries -= 1

      complete if @remaining_countries.zero?
    end

    def complete?
      super || country_names.none? { |name| present_in?(name) }
    end

    def accepts?(move)
      Instructions::RemoveInfluence === move.instruction &&
        correct_player?(move) &&
        move.instruction.influence == influence &&
        country_names.include?(move.instruction.country_name) &&
        present_in?(move.instruction.country_name) &&
        whole_amount?(move) &&
        removes_everything?(move)
    end

    def enough_left_for?(moves)
      moves.size <= @remaining_countries
    end

    def question
      "Remove all %s influence from a country (%s left)" % [
        influence, @remaining_countries
      ]
    end

    def possible_instructions
      country_names.map do |name|
        Instructions::RemoveInfluence.new(
             influence: influence,
                amount: countries.find(name).influence(influence),
          country_name: name
        )
      end
    end

    def present_in?(country_name)
      countries.find(country_name).presence?(influence)
    end

    def removes_everything?(move)
      country = countries.find(move.instruction.country_name)

      move.instruction.amount == country.influence(influence)
    end

  end
end
