module Instructions

  # Plays the card chosen by a player for the event. They are the phasing player,
  # even if the event belongs to their opponent.

  class PlayHeadline < Instruction

    fancy_accessor :player

    needs :headlines

    def initialize(player:)
      super

      self.player = player
    end

    def action
      card = headlines.remove(player)

      instructions = []

      instructions << SetPhasingPlayer.new(player: player)
      instructions << SnapshotCountries.new

      instructions << PlayCard.new(
        player: player,
        card_ref: card.ref,
        card_action: EVENT
      )

      instructions << DisposeCurrentCards.new
      instructions << ClearCountriesSnapshot.new

      instructions
    end

  end
end
