-- Press one of Device Hub's fold buttons (Closed, Partially Open, Open) for a simulator window.
-- Usage: osascript Scripts/duo_pose.applescript "<simulator name>" Open
-- simctl has no pose command, so Scripts/store_screenshots.sh opens the iPhone Duo through Device Hub's own control.
-- The terminal that runs it needs Accessibility access (System Settings > Privacy & Security > Accessibility).

on findButton(parentElement, wanted, depth)
	tell application "System Events"
		try
			set kids to UI elements of parentElement
		on error
			return missing value
		end try
		repeat with kid in kids
			try
				if role of kid is "AXButton" and help of kid is wanted then return kid
			end try
			if depth < 7 then
				set hit to my findButton(kid, wanted, depth + 1)
				if hit is not missing value then return hit
			end if
		end repeat
	end tell
	return missing value
end findButton

on run argv
	set deviceName to item 1 of argv
	set wanted to item 2 of argv
	tell application "System Events"
		set deviceWindow to (first window of (first process whose name is "DeviceHub") whose title starts with (deviceName & " –"))
	end tell
	set foldButton to my findButton(deviceWindow, wanted, 0)
	if foldButton is missing value then error "Device Hub has no " & wanted & " button for " & deviceName
	tell application "System Events" to click foldButton
	return "pressed " & wanted
end run
