module Arbitrators

  # The player moves their own influence from any country to another, as long as
  # their opponent doesn't control the country that it is moved to.
  #
  # They can stop at any time by playing a Noop instruction.

  class RelocateInfluence < MoveArbitrator

    fancy_accessor :player, :total_influence, :limit_per_country

    needs :countries

    # The +limit_per_country+ is for the countries that influence is moved to.

    def initialize(player:, total_influence:, limit_per_country:)
      super

      self.player = player
      self.total_influence = total_influence
      self.limit_per_country = limit_per_country

      @remaining_influence = total_influence

      @placed = Hash.new(0)
    end

    def after_execute(move)
      return complete if noop?(move)

      to = countries.find(move.instruction.to)

      @remaining_influence -= move.instruction.amount
      @placed[to.name] += move.instruction.amount

      complete if @remaining_influence.zero?
    end

    def complete?
      super || countries.none? { |country| country.presence?(player) }
    end

    def accepts?(move)
      correct_player?(move) && (noop?(move) || valid_relocation?(move))
    end

    def question
      "Move influence (%s left, up to %s to each country)" % [
        @remaining_influence, limit_per_country
      ]
    end

    def describe_passing
      "Stop moving influence"
    end

    # Every pair of countries, which can be a couple of thousand.

    def possible_instructions
      present = countries.select { |country| country.presence?(player) }

      relocations = present.product(countries.to_a).map do |from, to|
        Instructions::RelocateInfluence.new(
          influence: player, amount: 1, from: from.name, to: to.name
        )
      end

      [*relocations, Instructions::Noop.new]
    end

    def valid_relocation?(move)
      return false unless Instructions::RelocateInfluence === move.instruction

      amount = move.instruction.amount
      from   = countries.find(move.instruction.from)
      to     = countries.find(move.instruction.to)

      move.instruction.influence == player &&
        from != to &&
        !to.controlled_by?(player.opponent) &&
        whole_amount?(move) &&
        amount <= @remaining_influence &&
        amount <= from.influence(player) &&
        amount <= limit_per_country - @placed[to.name]
    end

  end
end
