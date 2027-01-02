module Arbitrators

  class ChangeInfluence < MoveArbitrator
    fancy_accessor :player, :influence, :country_names, :total_influence,
      :limit_per_country, :total_countries, :optional

    attr_reader :remaining_influence

    def initialize(player:, influence:, country_names:, total_influence:,
                   limit_per_country: nil, total_countries: nil,
                   optional: false)
      super

      self.player = player
      self.influence = influence
      self.country_names = country_names
      self.total_influence = total_influence

      # Optional
      self.limit_per_country = limit_per_country
      self.total_countries = total_countries

      # Can the player stop before the total is reached? They do so by playing
      # a Noop instruction.
      self.optional = optional

      @remaining_influence = total_influence

      @country_count = Hash.new(0)
    end

    # Once there is nowhere left to change influence there is nothing left for
    # the player to decide, even if less than the total has been changed. This
    # may be the case before the player has made any moves.

    def complete?
      super || country_names.none? { |name| changeable?(name) }
    end

    # Can at least one more influence be changed in the country?

    def changeable?(country_name)
      !exceeds_limit_for_country?(country_name, 1) &&
        !exceeds_total_countries?(country_name)
    end

    def after_execute(move)
      return complete if stopping?(move)

      country_name = move.instruction.country_name
      amount       = move.instruction.amount

      @remaining_influence -= amount
      @country_count[country_name] += amount

      complete if @remaining_influence.zero?
    end

    def accepts?(move)
      stopping?(move) || valid_change?(move)
    end

    def enough_left_for?(moves)
      names = moves.map { |move| move.instruction.country_name }

      moves.sum { |move| move.instruction.amount } <= remaining_influence &&
        (total_countries.nil? || (affected_countries | names).size <= total_countries)
    end

    # Says how much influence there is to change, and any limit on where, such as "3 left, 1
    # per country". Leaves out a limit if there was never enough influence to go over it.

    def describe_what_is_left
      left = ["%s left" % remaining_influence]

      if limit_per_country && limit_per_country < total_influence
        left << (limit_per_country == 1 ? "1 per country" :
                                          "up to %s per country" % limit_per_country)
      end

      if total_countries && total_countries < total_influence
        left << (total_countries == 1 ? "in one country" :
                                        "in up to %s countries" % total_countries)
      end

      left.join(", ")
    end

    # The kind of instruction that changes the influence. Each subclass has its own.

    def instruction_class
      raise NotImplementedError
    end

    def possible_instructions
      changes = country_names.map do |name|
        instruction_class.new(
          influence: influence, amount: 1, country_name: name
        )
      end

      optional ? [*changes, Instructions::Noop.new] : changes
    end

    def stopping?(move)
      optional &&
        Instructions::Noop === move.instruction &&
        correct_player?(move)
    end

    # TODO use minitest assertions?
    def valid_change?(move)
      country_name = move.instruction.country_name
      amount       = move.instruction.amount

      correct_player?(move) &&
        move.instruction.influence == influence &&
        country_names.include?(country_name) &&
        whole_amount?(move) &&
        amount <= remaining_influence &&
        !exceeds_limit_for_country?(country_name, amount) &&
        !exceeds_total_countries?(country_name)
    end

    def exceeds_limit_for_country?(country_name, amount)
      return false if limit_per_country.nil?

      @country_count[country_name] + amount > limit_per_country
    end

    def exceeds_total_countries?(country_name)
      return false if total_countries.nil?

      (affected_countries << country_name).uniq.size > total_countries
    end

    def affected_countries
      @country_count.keys
    end
  end

end
