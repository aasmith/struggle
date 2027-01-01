
COUP        = :coup
EVENT       = :event
INFLUENCE   = :influence
REALIGNMENT = :realignment
SPACE       = :space

OPERATIONS = [COUP, REALIGNMENT, INFLUENCE, SPACE]
OPERATIONS_OR_EVENT = [*OPERATIONS, EVENT]

# What a card, or a free move, is used for. To follow "Play Fidel for".
PURPOSES = {
  COUP        => "a coup",
  EVENT       => "the event",
  INFLUENCE   => "influence",
  REALIGNMENT => "realignment",
  SPACE       => "the space race"
}

# Regions
EE = EasternEurope  = "Eastern Europe"
WE = WesternEurope  = "Western Europe"
EU = Europe         = "Europe"
AS = Asia           = "Asia"
SE = SoutheastAsia  = "Southeast Asia"
AF = Africa         = "Africa"
ME = MiddleEast     = "Middle East"
CA = CentralAmerica = "Central America"
SA = SouthAmerica   = "South America"

# All regions used in normal scoring.
REGIONS = [Europe, Asia, Africa, MiddleEast, CentralAmerica, SouthAmerica]
