require "helper"
require "struggle/command_line"

# What a player reads before they decide something. The other player's cards are new to
# them, so it has what is written on each one.

class NewsTest < Struggle::Test

  def setup
    @game = Game.new
  end

  def test_card_that_was_played
    start_action_round @game, USSR, holding: %w(Fidel)
    make USSR, play_card(USSR, "Fidel", EVENT)

    decision = news.index("USSR: Play Fidel for the event")

    assert_equal "Fidel (USSR event, 2 ops): #{description("Fidel")}", news[decision + 1]
  end

  # That's the first thing to know about a card.
  def test_whose_event_it_is
    {
      "Fidel"            => "USSR event, 2 ops",
      "TrumanDoctrine"   => "US event, 1 op",
      "Nasser"           => "USSR event, 1 op",
      "SaltNegotiations" => "neutral event, 3 ops",
      "AsiaScoring"      => "scoring card",
      "TheChinaCard"     => "4 ops"
    }.each do |card_ref, kind|
      game = Game.new
      card = game.cards.find_by_ref(card_ref)

      game.game_log.write "Look at this"
      game.game_log.show card

      assert_equal ["Look at this", "#{card.name} (#{kind}): #{card.description}"],
        news(game), card_ref
    end
  end

  # The event and the operations are both in the log, but it's the same card.
  def test_opponents_card_is_only_explained_once
    start_action_round @game, USSR, holding: %w(DuckAndCover)
    make USSR, play_card(USSR, "DuckAndCover", INFLUENCE)

    place_influence_until_finished

    assert_equal 2, news.count { |line| line.include?("Play Duck and Cover for") }
    assert_equal 1, explained("DuckAndCover")
  end

  # They are revealed together, and played after that.
  def test_headlines
    @game.engine.add_work_item Instructions::HeadlinePhase.new

    choose_headline @game, USSR, "Nasser"

    # It's still a secret.
    assert_equal 0, explained("Nasser")

    choose_headline @game, US, "DuckAndCover"
    @game.hint

    lines = news

    { USSR => "Nasser", US => "DuckAndCover" }.each do |player, card_ref|
      assert_equal 1, explained(card_ref)

      name     = @game.cards.find_by_ref(card_ref).name
      revealed = lines.index { |line| line.match?(/\A#{player} headlines.*#{name}/) }

      assert lines[revealed + 1].start_with?("#{name} (")
    end
  end

  # These don't play the card, or not straight away, but both players have seen it.
  def test_cards_that_are_seen_because_of_an_event
    %w(FiveYearPlan GrainSalesToSoviets Terrorism MissileEnvy).each do |card_ref|
      @game = Game.new
      give_cards @game, USSR, "Comecon"
      @game.phasing_player.player = US

      play_event @game, card_ref, player: US
      @game.hint

      assert_equal 1, explained("Comecon"), card_ref
    end
  end

  def test_card_that_was_taken_from_the_discards
    @game.discards << @game.cards.find_by_ref("Comecon")
    @game.engine.add_work_item(
      Instructions::ReclaimCard.new(player: US, card_ref: "Comecon")
    )
    @game.hint

    assert_equal 1, explained("Comecon")
  end

  def test_nothing_from_before
    start_action_round @game, USSR, holding: %w(Fidel)
    make USSR, play_card(USSR, "Fidel", EVENT)

    read = @game.game_log.lines.size

    assert_empty news(from: read)

    @game.game_log.write "Something else"

    assert_equal ["Something else"], news(from: read)
  end

  # They could have read about it a long time ago.
  def test_card_is_explained_again_after_reading_about_it
    fidel = @game.cards.find_by_ref("Fidel")

    2.times do
      @game.game_log.write "Look at this"
      @game.game_log.show fidel
    end

    assert_equal ["Look at this", "Fidel (USSR event, 2 ops): #{fidel.description}"],
      news(from: 1)
  end

  # After continuing a game, the news is everything so far. A card can come up more than
  # once, and the player would only see the last time.
  def test_card_is_explained_again_if_the_first_time_does_not_fit
    fidel = @game.cards.find_by_ref("Fidel")

    log = @game.game_log
    log.write "First"
    log.show  fidel
    log.write(*["Something else"] * 36)
    log.write "Second"
    log.show  fidel

    assert_equal 1, explained("Fidel")
    assert_match(/\AFidel/, news.last)
  end

  def test_name_stands_out
    @game.game_log.write "Look at this"
    @game.game_log.show @game.cards.find_by_ref("Fidel")

    style = CommandLine::Style.new(enabled: true)

    assert_equal "\e[1mFidel\e[0m (\e[91mUSSR event\e[0m, 2 ops): #{description("Fidel")}",
      news(style: style).last
  end

  ## Helpers

  def news(game = @game, from: 0, style: CommandLine::Style.new(enabled: false))
    CommandLine::News.new(
      game.game_log, from: from, window: CommandLine::Window.new(136, 36), style: style
    ).lines.map(&:strip)
  end

  # How many times does it say what is written on the card?
  def explained(card_ref)
    news.count { |line| line.end_with?("): #{description(card_ref)}") }
  end

  def description(card_ref)
    @game.cards.find_by_ref(card_ref).description
  end

  def make(player, instruction)
    assert_move_accepted @game, player, instruction
    @game.hint
  end

  # Until the game has nothing left to ask.
  def place_influence_until_finished
    while @game.hint
      @game.accept(@game.legal_moves.first)
    end
  end

end
