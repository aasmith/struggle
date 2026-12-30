# Include this in a modifier for events that protect countries from coups or
# realignments, even if they are free.

module CountryProtection

  # Is the +country+ protected from the +player+? The +operation+ is what they want to
  # do there, which is either COUP or REALIGNMENT.

  def protects?(country, player, operation)
    false
  end

end
