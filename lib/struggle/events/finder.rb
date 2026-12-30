module Events

  # Finds and instantiates events that are stored in the Events module.
  class Finder

    def initialize(injector)
      @injector = injector
    end

    # The +player+ is the one who is playing the event. Only needed if they might
    # not be the phasing player. See NeutralEvent.

    def find(event_name, action = EVENT, player: nil)
      # Spacing a card never does anything extra.
      return if action == SPACE

      namespace = case action
                  when INFLUENCE, COUP, REALIGNMENT then OperationsEvents
                  when EVENT                        then CardEvents
                  else raise ArgumentError, "Invalid action #{action.inspect}"
                  end

      if namespace.constants.include? event_name.to_sym
        event_class = namespace.const_get(event_name)
        build event_class, player

      elsif action == EVENT
        # Event lookup should never fail. For other actions it is normal to
        # find nothing, as few cards do anything extra when not played for
        # the event.
        fail "Event for #{event_name}:#{action} not found"
      end
    end

    def build(event_class, player)
      event_instance = event_class.new
      event_instance.player = player if NeutralEvent === event_instance
      @injector.inject(event_instance)
      event_instance
    end

  end
end

