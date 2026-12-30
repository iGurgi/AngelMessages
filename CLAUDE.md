# AngelMessages

## Dependencies

Never fork, copy or patch Flutter, plugins or other dependencies, and don't use `dependency_overrides`. If the problem is in a dependency, upgrade to a published version that fixes it. If there isn't one, don't open a pull request: comment on the issue with what you found, and stop.

## Releases

Before moving `release` up to `main`, make sure `ios/TestFlight/WhatToTest.en-US.txt` on `main` describes what testers should try since the last release. It becomes "What to Test" in TestFlight. If it's out of date, update it and get that merged to `main` first; never commit to `release` directly. See "Branches and releases" in README.md.
