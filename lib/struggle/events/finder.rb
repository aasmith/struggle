module Events

  # Finds and instantiates events that are stored in the CardEvents module.
  class Finder

    def initialize(injector)
      @injector = injector
    end

    # Every card has an event, so this should never fail.
    #
    # The +player+ is the one who is playing the event. Only needed if they might
    # not be the phasing player. See NeutralEvent.

    def find(card_ref, player: nil)
      unless CardEvents.constants.include?(card_ref.to_sym)
        fail "Event for #{card_ref} not found"
      end

      build CardEvents.const_get(card_ref), player
    end

    def build(event_class, player)
      event_instance = event_class.new
      event_instance.player = player if NeutralEvent === event_instance
      @injector.inject(event_instance)
      event_instance
    end

  end
end

