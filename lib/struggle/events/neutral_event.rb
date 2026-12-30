module Events

  # Include this in an event that belongs to whoever plays it, instead of always
  # being for the US or the USSR.
  #
  # That is usually the phasing player. If another event lets their opponent play
  # one, then the +player+ has to be given to Events::Finder#find. The phasing
  # player doesn't change, so is still responsible for DEFCON.

  module NeutralEvent

    def self.included(event_class)
      event_class.needs :phasing_player
    end

    attr_writer :player

    def player
      @player || phasing_player
    end

  end
end
