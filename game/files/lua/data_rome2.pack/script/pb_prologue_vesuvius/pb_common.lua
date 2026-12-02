



-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	COMMON SCRIPT
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

function Hide_Units(uc)
	uc:fire_at_will(false);
	uc:change_enabled(false);
	uc:set_invisible_to_all(true);
end;

function Show_Units(uc)
	uc:fire_at_will(true);
	uc:change_enabled(true);
	uc:set_invisible_to_all(false);
	uc:halt();
end;

function Disappear_Units(sunit, suppress_comment)
	if not suppress_comment then
		bm:out("Disappearing " .. sunit.name);
	end;
	
	sunit.uc:kill();
	Hide_Units(sunit.uc);
end;


function Display_Subtitles(text, duration, position)
	local bm = get_bm();
	local subtitles = bm:subtitles();
	local position = position or "top_centre";

	bm:out("Displaying subtitle [" .. text .. "] for " .. tostring(duration) .. "ms");
	
	bm:remove_process("Subtitle_Clear");
	
	subtitles:end_subtitles();	
	subtitles:clear();
	subtitles:begin(position);
	subtitles:push_back_subtitle_entry(0, duration, text);
	
	bm:callback(function() subtitles:end_subtitles() end, duration, "Subtitle_Clear");
end;





















