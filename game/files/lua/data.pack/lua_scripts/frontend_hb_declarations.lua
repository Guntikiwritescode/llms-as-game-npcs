








fesequences_intro = {};




fesequences_intro.Alesia = fe_hb_sequence:new(
	"Alesia", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Alesia") end
);

fesequences_intro.Alesia:add_advice("Rom.HB.AL.Pre_01", "Rom.HB.AL.Pre_02", "Rom.HB.AL.Pre_03", "Rom.HB.AL.Pre_04", "Rom.HB.AL.Pre_05");

fesequences_intro.Alesia:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Alesia:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Alesia:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Alesia:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Alesia:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Alesia:play_graphic("battle", 3, 1000, 0, 0);






fesequences_intro.Cannae = fe_hb_sequence:new(
	"Cannae", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Cannae") end
);

fesequences_intro.Cannae:add_advice("Rom.HB.CN.Pre_01", "Rom.HB.CN.Pre_02", "Rom.HB.CN.Pre_03", "Rom.HB.CN.Pre_04", "Rom.HB.CN.Pre_05");

fesequences_intro.Cannae:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Cannae:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Cannae:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Cannae:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Cannae:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Cannae:play_graphic("battle", 3, 1000, 0, 0);






fesequences_intro.Carrhae = fe_hb_sequence:new(
	"Carrhae", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Carrhae") end
);

fesequences_intro.Carrhae:add_advice("Rom.HB.CR.Pre_00", "Rom.HB.CR.Pre_01", "Rom.HB.CR.Pre_02", "Rom.HB.CR.Pre_03", "Rom.HB.CR.Pre_04", "Rom.HB.CR.Pre_05", "Rom.HB.CR.Pre_06");

fesequences_intro.Carrhae:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Carrhae:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Carrhae:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Carrhae:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Carrhae:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Carrhae:play_graphic("battle", 3, 1000, 0, 0);





fesequences_intro.Carthage = fe_hb_sequence:new(
	"Carthage", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Carthage") end
);

fesequences_intro.Carthage:add_advice("Rom.HB.SC.Pre_01", "Rom.HB.SC.Pre_02", "Rom.HB.SC.Pre_03", "Rom.HB.SC.Pre_04", "Rom.HB.SC.Pre_05");

fesequences_intro.Carthage:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Carthage:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Carthage:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Carthage:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Carthage:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Carthage:play_graphic("battle", 3, 1000, 0, 0);




fesequences_intro.Cynoscephalae = fe_hb_sequence:new(
	"Cynoscephalae", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Cynoscephalae") end
);

fesequences_intro.Cynoscephalae:add_advice("Rom.HB.CY.Pre_01", "Rom.HB.CY.Pre_02", "Rom.HB.CY.Pre_03", "Rom.HB.CY.Pre_04", "Rom.HB.CY.Pre_05");

fesequences_intro.Cynoscephalae:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Cynoscephalae:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Cynoscephalae:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Cynoscephalae:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Cynoscephalae:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Cynoscephalae:play_graphic("battle", 3, 1000, 0, 0);




fesequences_intro.Nile = fe_hb_sequence:new(
	"Nile", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Nile") end
);

fesequences_intro.Nile:add_advice("Rom.HB.NI.Pre_01", "Rom.HB.NI.Pre_02", "Rom.HB.NI.Pre_03", "Rom.HB.NI.Pre_04", "Rom.HB.NI.Pre_05");

fesequences_intro.Nile:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Nile:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Nile:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Nile:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Nile:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Nile:play_graphic("battle", 3, 1000, 0, 0);



fesequences_intro.Pharsalus = fe_hb_sequence:new(
	"Pharsalus", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Pharsalus") end
);

fesequences_intro.Pharsalus:add_advice("Rom.HB.PH.Pre_01", "Rom.HB.PH.Pre_02", "Rom.HB.PH.Pre_03", "Rom.HB.PH.Pre_04", "Rom.HB.PH.Pre_05", "Rom.HB.PH.Pre_06");

fesequences_intro.Pharsalus:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Pharsalus:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Pharsalus:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Pharsalus:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Pharsalus:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Pharsalus:play_graphic("battle", 3, 1000, 0, 0);




fesequences_intro.Raphia = fe_hb_sequence:new(
	"Raphia", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Raphia") end
);

fesequences_intro.Raphia:add_advice("Rom.HB.RA.Pre_01", "Rom.HB.RA.Pre_02", "Rom.HB.RA.Pre_03", "Rom.HB.RA.Pre_04");

fesequences_intro.Raphia:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Raphia:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Raphia:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Raphia:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Raphia:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Raphia:play_graphic("battle", 3, 1000, 0, 0);




fesequences_intro.Silarus_River = fe_hb_sequence:new(
	"Silarus_River", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Silarus_River") end
);

fesequences_intro.Silarus_River:add_advice("Rom.HB.SR.Pre_01", "Rom.HB.SR.Pre_02", "Rom.HB.SR.Pre_03", "Rom.HB.SR.Pre_04", "Rom.HB.SR.Pre_05", "Rom.HB.SR.Pre_06");

fesequences_intro.Silarus_River:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Silarus_River:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Silarus_River:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Silarus_River:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Silarus_River:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Silarus_River:play_graphic("battle", 3, 1000, 0, 0);



fesequences_intro.Teutoburg_Forest = fe_hb_sequence:new(
	"Teutoburg_Forest", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Teutoburg_Forest") end
);

fesequences_intro.Teutoburg_Forest:add_advice("Rom.HB.TF.Pre_01", "Rom.HB.TF.Pre_02", "Rom.HB.TF.Pre_03", "Rom.HB.TF.Pre_04");

fesequences_intro.Teutoburg_Forest:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Teutoburg_Forest:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Teutoburg_Forest:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Teutoburg_Forest:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Teutoburg_Forest:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Teutoburg_Forest:play_graphic("battle", 3, 1000, 0, 0);




fesequences_intro.Watling_Street = fe_hb_sequence:new(
	"Watling_Street", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Watling_Street") end
);

fesequences_intro.Watling_Street:add_advice("Rom.HB.WS.Pre_01", "Rom.HB.WS.Pre_02", "Rom.HB.WS.Pre_03", "Rom.HB.WS.Pre_04", "Rom.HB.WS.Pre_05");

fesequences_intro.Watling_Street:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Watling_Street:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Watling_Street:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Watling_Street:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Watling_Street:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Watling_Street:play_graphic("battle", 3, 1000, 0, 0);





fesequences_intro.Zama = fe_hb_sequence:new(
	"Zama", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Zama") end
);

fesequences_intro.Zama:add_advice("Rom.HB.ZA.Pre_01", "Rom.HB.ZA.Pre_02", "Rom.HB.ZA.Pre_03", "Rom.HB.ZA.Pre_04", "Rom.HB.ZA.Pre_05");

fesequences_intro.Zama:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Zama:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Zama:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Zama:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Zama:play_graphic("arminius", 2, 1000, 4, 1000);
fesequences_intro.Zama:play_graphic("battle", 3, 1000, 0, 0);






fesequences_intro.Zela = fe_hb_sequence:new(
	"Zela", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Zela") end
);

fesequences_intro.Zela:add_advice("Rom.HB.ZE.Pre_01", "Rom.HB.ZE.Pre_02", "Rom.HB.ZE.Pre_03");

fesequences_intro.Zela:add_graphic("varus", "fade_in", 750, "fade_out", 750);
fesequences_intro.Zela:add_graphic("arminius", "fade_in", 750, "fade_out", 750);
fesequences_intro.Zela:add_graphic("battle", "fade_in", 750, "fade_out", 750);

fesequences_intro.Zela:play_graphic("varus", 1, 3000, 3, 1000);
fesequences_intro.Zela:play_graphic("arminius", 2, 1000, 3, 1000);
fesequences_intro.Zela:play_graphic("battle", 3, 1000, 0, 0);