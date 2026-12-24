// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by an MIT-style license that can be found
// in the LICENSE file.

import expect show *
import location show Location
import location.api show LocationService
import system.services show ServiceHandler ServiceProvider

class Provider extends ServiceProvider implements ServiceHandler:
  constructor:
    super "test/location" --major=1 --minor=0
    provides LocationService.SELECTOR --handler=this

  handle index/int arguments/any --gid/int --client/int -> any:
    if index == LocationService.CURRENT-LOCATION-INDEX:
      return (Location 10.5 56.25).to-byte-array
    unreachable

/** Tests that a provider is found that is installed after the first call. */
main:
  expect-null Location.current
  // Only the first call waits for a provider.
  duration := Duration.of: 10.repeat: expect-null Location.current
  expect duration < (Duration --ms=900)

  provider := Provider
  provider.install
  expect-equals (Location 10.5 56.25) Location.current
  expect-equals (Location 10.5 56.25) Location.current
  provider.uninstall
