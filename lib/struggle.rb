require 'delegate'
require 'pp'
require 'set'

require "struggle/constants"

require "struggle/stack"
require "struggle/engine"
require "struggle/injection"
require "struggle/arguments"
require "struggle/observer"
require "struggle/observers"

require "struggle/move"
require "struggle/work_item"
require "struggle/instruction"
require "struggle/anytime_move"
require "struggle/move_arbitrator"
require "struggle/guard_resolver"
require "struggle/guard"
require "struggle/scoring_modifier"
require "struggle/card_play_reaction"
require "struggle/action_round_reaction"
require "struggle/card_restriction"
require "struggle/event_requirements"
require "struggle/extra_action_round"
require "struggle/revealed_hand"
require "struggle/trap"

require "struggle/coup_modifier"
require "struggle/realignment_modifier"
require "struggle/influence_restriction"
require "struggle/die_roll_modifiers"
require "struggle/ops_counter"
require "struggle/ops_modifier"
require "struggle/ops_modifiers"
require "struggle/war_resolver"

require "struggle/instructions"
require "struggle/arbitrators"
require "struggle/guards"
require "struggle/events"
require "struggle/modifiers"

# TODO delete or graduate components out of here.
require "struggle/models"

require "struggle/data/countries"

require "struggle/action_round"
require "struggle/card"
require "struggle/cards"
require "struggle/china_card"
require "struggle/countries"
require "struggle/country"
require "struggle/deck"
require "struggle/defcon"
require "struggle/die"
require "struggle/events_in_effect"
require "struggle/events_this_turn"
require "struggle/final_scoring"
require "struggle/hands"
require "struggle/headline_card_selection"
require "struggle/headline_phase"
require "struggle/headlines"
require "struggle/military_ops"
require "struggle/original_countries"
require "struggle/phasing_player"
require "struggle/region"
require "struggle/rounds_left"
require "struggle/space_race"
require "struggle/superpowers"
require "struggle/turn_marker"
require "struggle/victory"
require "struggle/victory_track"

require "struggle/game"

class Struggle
  VERSION = "1.0.0"
end

DEBUG_ENGINE = ENV["STRUGGLE_DEBUG_ENGINE"]

def log(*stuff)
  puts(*stuff.map { |line| ">> " + line.to_s }) if $logging
end

