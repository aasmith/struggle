module Instructions

  # For the instructions that change DEFCON. Writes the change to the log, unless it's the
  # same as it was.

  module ChangesDefcon

    def change_defcon
      before = defcon.value

      yield

      return if defcon.value == before

      log "DEFCON goes from %s to %s." % [before, defcon.value]
    end

  end
end
