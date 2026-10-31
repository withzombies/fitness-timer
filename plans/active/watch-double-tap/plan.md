# Apple Watch Double Tap primary action

Double Tap (index finger and thumb, Series 9 / Ultra 2 and later) presses the one control an app marks with
`.handGestureShortcut(.primaryAction)`. A person mid-set can then start, pause, resume, count an AMRAP round or start
rest one-handed. `PrimaryAction.resolve` (Domain) chooses the control from the session state and mode; the watch views
mark only that control, and no control on the controls list, where Double Tap scrolls.

Acceptance: the resolver table is unit-tested; every watch control still works by touch; on a Series 9 or later each
state in the table responds to Double Tap.
