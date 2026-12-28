module Instructions

  # An invasion by the phasing player, in a country of their choosing.

  class WarInvasion < Instruction

    include WarResolver

    fancy_accessor :country_name

    needs :countries, :die, :phasing_player

    def initialize(country_name:)
      super

      self.country_name = country_name
    end

    def action
      victory = resolve_war(
               player: phasing_player,
         country_name: country_name,
        victory_range: victory_range,
      )

      Instructions::WarOutcomeFactory.build(
              player: phasing_player,
        country_name: country_name,
             victory: victory,
        military_ops: military_ops,
            vp_award: vp_award
      )
    end

    def military_ops
      raise NotImplementedError
    end

    def victory_range
      raise NotImplementedError
    end

    def vp_award
      raise NotImplementedError
    end

  end

end
