# Kafo October 20 change report

Implemented: Android applicationId/namespace and MainActivity package `kafo.hypermarket`; Android/iOS display name; localized app name; development version `1.0.0+1`; removed scanner uniqueNumber fallback so unit barcode matching is required; phone launcher attempts external dialer directly; read-only AdminProfile route; shared floating navigation component used in delivery; category grid spacing and shape changes.

Not yet complete: admin floating navigation entry/profile access, all contact icon call sites, comprehensive Design System enforcement, advanced category redesign, message overflow reproduction/fix, Firebase integration, backend tests, iOS builds, AAB signing. Flutter CLI not available in this environment; no compile/analyze/test success asserted.

The archive intentionally excludes `.git`, `.dart_tool`, build output, key.properties and keystore secrets. Restore local signing files only on your machine.
