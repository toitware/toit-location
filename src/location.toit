// Copyright (C) 2021 Toitware ApS. All rights reserved.
// Use of this source code is governed by an MIT-style license that can be found
// in the LICENSE file.

import encoding.tison
import .api as api

/**
Support for latitude and longitude-based locations.
*/

/// Cached location client used by $Location.current.
/// Null as long as no provider was found.
location-client_/api.LocationClient? := null

/// Whether $Location.current has already given a provider the time to appear.
has-waited-for-provider_/bool := false

/**
A location in a geographical coordinate system.
A location is comprised of a latitude and a longitude.
*/
class Location:
  /** The latitude. */
  latitude/float
  /** The longitude. */
  longitude/float

  /** Constructs a location with the given $latitude and $longitude. */
  constructor .latitude/float .longitude/float:

  /**
  Constructs a location from the given bytes.

  This is the inverse of $to-byte-array.
  */
  constructor.deserialize bytes/ByteArray:
    values := tison.decode bytes
    latitude = values[0]
    longitude = values[1]

  /**
  Gets the current location if available.

  Waits up to a second for a provider when it is called for the first time.
  */
  static current -> Location?:
    if not location-client_:
      timeout := has-waited-for-provider_ ? null : (Duration --s=1)
      has-waited-for-provider_ = true
      location-client_ = (api.LocationClient).open --timeout=timeout --if-absent=: null
    client := location-client_
    return client and client.current-location

  /** See $super. */
  stringify:
    return "$(component-string_ latitude "N" "S"), $(component-string_ longitude "E" "W")"

  /**
  Serializes this location.

  Produces valid input to $Location.deserialize.
  */
  to-byte-array:
    return tison.encode [latitude, longitude]

  component-string_ value/float positive/string negative/string -> string:
    return "$(%3.5f value.abs)$(value >= 0 ? positive : negative)"

  /** See $super. */
  operator == other:
    if other is not Location: return false
    return latitude == other.latitude and longitude == other.longitude

  /** The hash code of this location. */
  hash-code -> int:
    return latitude.bits * 13 + longitude.bits * 17
