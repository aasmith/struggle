require "helper"

# Players get to see which events are in effect, so each one has to use the name of its
# own card.

class NamesInEffectTest < Struggle::Test

  def test_every_event_is_in_effect_under_the_name_of_its_card
    Events::CardEvents.constants.map(&:to_s).each do |card_ref|
      game = game_with_event(card_ref)
      game.hint

      names = game.events_in_effect.to_a

      [US, USSR].each do |player|
        names += game.events_this_turn.affecting(player)
      end

      assert_empty names - [card_ref], card_ref
    end
  end

end
