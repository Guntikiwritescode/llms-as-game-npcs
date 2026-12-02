
BOOL_Show_Smoke_Effects = true;

function Start_Initial_Effects()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_Initial_Effects");
		bm:start_terrain_effect("Smoke_Large_West_1")
		bm:start_terrain_effect("Fire_Smoke_Large_East_1")
		bm:start_terrain_effect("Beach_Fire_Small_East_1")
		bm:start_terrain_effect("Beach_Fire_Small_East_2")
		bm:start_terrain_effect("Beach_Fire_Small_east_3")
		--bm:start_terrain_effect("Beach_Fire_Small_East_4")
		bm:start_terrain_effect("Beach_Fire_Small_West_1")
	end;
end;

----------------------------------------------------------------
---------------------------- EAST ------------------------------
----------------------------------------------------------------

function Start_East_Effects_Phase_1()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_East_Effects_Phase_1");
		bm:start_terrain_effect("Fire_Smoke_Small_East_1")
		bm:start_terrain_effect("Fire_Smoke_Small_East_2")
		bm:start_terrain_effect("Fire_Smoke_Small_East_3")
		bm:start_terrain_effect("Smoke_Large_Faint_West_1")
		bm:start_terrain_effect("Smoke_Centre_2")
	end;
end;

function Start_East_Effects_Phase_2()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_East_Effects_Phase_2");
		bm:start_terrain_effect("Fire_Smoke_Large_East_3")
		bm:start_terrain_effect("Fire_Smoke_Large_East_4")
		bm:start_terrain_effect("Fire_Smoke_Large_East_6")
		bm:start_terrain_effect("Smoke_Centre_1")
	end;
end;

function Start_East_Effects_Phase_3()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_East_Effects_Phase_3");
		bm:start_terrain_effect("Fire_Smoke_Large_East_5")
		bm:start_terrain_effect("Fire_Smoke_Large_East_2")
		bm:start_terrain_effect("Fire_Smoke_Small_East_5")
		bm:start_terrain_effect("Fire_Smoke_Small_East_4")
	end;
end;

----------------------------------------------------------------
---------------------------- WEST ------------------------------
----------------------------------------------------------------


function Start_West_Effects_Phase_1()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_West_Effects_Phase_1");
		bm:start_terrain_effect("Smoke_Giant_West_1")
		bm:start_terrain_effect("Smoke_Large_Faint_West_2")
	end;
end;

function Start_West_Effects_Phase_2()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_West_Effects_Phase_2");
		bm:start_terrain_effect("Smoke_Large_Faint_West_3")
	end;
end;

function Start_West_Effects_Phase_3()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_West_Effects_Phase_3");
		bm:start_terrain_effect("Smoke_Large_Faint_West_5")
		bm:start_terrain_effect("Smoke_Large_Faint_West_4")
	end;
end;

----------------------------------------------------------------
---------------------------- NORTH -----------------------------
----------------------------------------------------------------

function Start_North_Effects()
	if BOOL_Show_Smoke_Effects then
		bm:out("Start_North_Effects");
		bm:start_terrain_effect("Smoke_Giant_North_1")
		bm:start_terrain_effect("Smoke_Large_Faint_North_1")
		bm:start_terrain_effect("Smoke_Large_Faint_North_2")
		bm:start_terrain_effect("Smoke_Large_North_1")
		bm:start_terrain_effect("Smoke_Large_North_2")
		bm:start_terrain_effect("Fire_Large_North_1")
		bm:start_terrain_effect("Fire_Large_North_2")
		bm:start_terrain_effect("Fire_Large_North_3")
		bm:start_terrain_effect("Fire_Large_North_4")
		
	end;
end;