








fesequences_intro = {};


fesequences_intro.Nile = fe_hb_sequence:new(
	"Nile", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Nile") end
);

fesequences_intro.Nile:add_advice("Rom.HB.NI.Pre_01", "Rom.HB.NI.Pre_02", "Rom.HB.NI.Pre_03", "Rom.HB.NI.Pre_04", "Rom.HB.NI.Pre_05");

fesequences_intro.Nile:add_graphic("cleopatra_portrait", "fade_in", 3000, "fade_out", 3000);
fesequences_intro.Nile:add_graphic("caesar_portrait", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("ptolemy2_portrait", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("map_panel", "desaturate", 3000, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_nile_map", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("subs_panel", "fade_in", 500, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("alexandria_city", "fade_in", 1000, "fade_out", 4000);
fesequences_intro.Nile:add_graphic("hb_rome_army1", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Nile:add_graphic("hb_rome_army2", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Nile:add_graphic("hb_egypt_army1", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Nile:add_graphic("hb_pontus_army1", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Nile:add_graphic("hb_battle_alexandria", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip1", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip2", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip3", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip4", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip5", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip6", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip7", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip8", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip9", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip10", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_marchpip11", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_pontus_army2", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Nile:add_graphic("hb_rome_marchpip1", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_rome_marchpip2", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_rome_marchpip3", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_rome_marchpip4", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_rome_marchpip5", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_rome_marchpip6", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_rome_marchpip7", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_marchpip1", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_marchpip2", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_marchpip3", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_marchpip4", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_marchpip5", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_marchpip6", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_marchpip7", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_rome_army3", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_egypt_army2", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Nile:add_graphic("hb_battle_nile", "fade_in", 1000, "fade_out", 1000);

fesequences_intro.Nile:play_graphic("map_panel", 1, 0, 2, 0);
fesequences_intro.Nile:play_graphic("hb_nile_map", 1, 1000, 6, 0);
fesequences_intro.Nile:play_graphic("subs_panel", 1, 100, 6, 0);
fesequences_intro.Nile:play_graphic("cleopatra_portrait", 1, 2000, 2, 2000);
fesequences_intro.Nile:play_graphic("ptolemy2_portrait", 1, 3500, 6, 0);
fesequences_intro.Nile:play_graphic("caesar_portrait", 2, 0, 6, 0);
fesequences_intro.Nile:play_graphic("alexandria_city", 2, 4000, 4, 4000);
fesequences_intro.Nile:play_graphic("hb_rome_army1", 2, 4000, 4, 4000);
fesequences_intro.Nile:play_graphic("hb_egypt_army1", 2, 4000, 4, 4000);
fesequences_intro.Nile:play_graphic("hb_battle_alexandria", 2, 4000, 4, 5000);
fesequences_intro.Nile:play_graphic("hb_pontus_army1", 3, 200, 3, 2000);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip1", 3, 1000, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip2", 3, 1700, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip3", 3, 2400, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip4", 3, 3100, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip5", 3, 3800, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip6", 3, 4500, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip7", 3, 5200, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip8", 3, 5900, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip9", 3, 6600, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip10", 3, 7300, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_marchpip11", 3, 8000, 3, 8700);
fesequences_intro.Nile:play_graphic("hb_pontus_army2", 3, 8700, 4, 7000);
fesequences_intro.Nile:play_graphic("hb_rome_marchpip1", 4, 3700, 4, 6800);
fesequences_intro.Nile:play_graphic("hb_rome_marchpip2", 4, 4400, 4, 6800);
fesequences_intro.Nile:play_graphic("hb_rome_marchpip3", 4, 5100, 4, 6800);
fesequences_intro.Nile:play_graphic("hb_rome_marchpip4", 4, 5800, 4, 6800);
fesequences_intro.Nile:play_graphic("hb_rome_army2", 4, 6800, 5, 3900);
fesequences_intro.Nile:play_graphic("hb_egypt_marchpip1", 4, 3000, 5, 0);
fesequences_intro.Nile:play_graphic("hb_egypt_marchpip2", 4, 4000, 5, 0);
fesequences_intro.Nile:play_graphic("hb_egypt_marchpip3", 4, 5000, 5, 0);
fesequences_intro.Nile:play_graphic("hb_egypt_marchpip4", 4, 6000, 5, 4100);
fesequences_intro.Nile:play_graphic("hb_egypt_marchpip5", 5, 2000, 5, 4100);
fesequences_intro.Nile:play_graphic("hb_egypt_marchpip6", 5, 2700, 5, 4100);
fesequences_intro.Nile:play_graphic("hb_egypt_marchpip7", 5, 3400, 5, 4100);
fesequences_intro.Nile:play_graphic("hb_rome_marchpip5", 5, 3900, 5, 6000);
fesequences_intro.Nile:play_graphic("hb_rome_marchpip6", 5, 4600, 5, 6000);
fesequences_intro.Nile:play_graphic("hb_rome_marchpip7", 5, 5300, 5, 6000);
fesequences_intro.Nile:play_graphic("hb_egypt_army2", 5, 4100, 6, 0)
fesequences_intro.Nile:play_graphic("hb_battle_nile", 5, 6000, 6, 0)
fesequences_intro.Nile:play_graphic("hb_rome_army3", 5, 6000, 6, 0)


fesequences_intro.Raphia = fe_hb_sequence:new(
	"Raphia", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Raphia") end
);

fesequences_intro.Raphia:add_advice("Rom.HB.RA.Pre_01", "Rom.HB.RA.Pre_02", "Rom.HB.RA.Pre_03", "Rom.HB.RA.Pre_04");

fesequences_intro.Raphia:add_graphic("antiochus_portrait", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("ptolemy_portrait", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("tf_battle", "fade_in", 750, "fade_out", 750);
fesequences_intro.Raphia:add_graphic("map_panel", "desaturate", 3000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_raphia_map", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("subs_panel", "fade_in", 500, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucidland", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egyptland", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_raphia", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egypt_army3", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_army1", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_battle_raphia", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egypt_marchpip8", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egypt_marchpip9", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egypt_marchpip10", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egypt_marchpip11", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egypt_marchpip12", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_egypt_marchpip13", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip1", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip2", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip3", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip4", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip5", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip6", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip7", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip8", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip9", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip10", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip11", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip12", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip13", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip14", "fade_in", 300, "fade_out", 1000);
fesequences_intro.Raphia:add_graphic("hb_seleucid_marchpip15", "fade_in", 300, "fade_out", 1000);

fesequences_intro.Raphia:play_graphic("map_panel", 1, 0, 2, 0);
fesequences_intro.Raphia:play_graphic("hb_raphia_map", 1, 1000, 5, 0);
fesequences_intro.Raphia:play_graphic("subs_panel", 1, 100, 6, 0);
fesequences_intro.Raphia:play_graphic("antiochus_portrait", 2, 2000, 5, 0);
fesequences_intro.Raphia:play_graphic("ptolemy_portrait", 3, 1000, 5, 0);
fesequences_intro.Raphia:play_graphic("tf_battle", 3, 1000, 0, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucidland", 1, 6000, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egyptland", 1, 6000, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_army1", 2, 11250, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_battle_raphia", 4, 5250, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_raphia", 2, 10500, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egypt_marchpip8", 4, 750, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egypt_marchpip9", 4, 1500, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egypt_marchpip10", 4, 2250, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egypt_marchpip11", 4, 3000, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egypt_marchpip12", 4, 3750, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egypt_marchpip13", 4, 4500, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_egypt_army3", 4, 5250, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip15", 2, 0, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip14", 2, 750, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip13", 2, 1500, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip12", 2, 2250, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip11", 2, 3000, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip10", 2, 3750, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip9", 2, 4500, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip8", 2, 5250, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip7", 2, 6000, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip6", 2, 6750, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip5", 2, 7500, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip4", 2, 8250, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip3", 2, 9000, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip2", 2, 9750, 5, 0);
fesequences_intro.Raphia:play_graphic("hb_seleucid_marchpip1", 2, 10500, 5, 0);


fesequences_intro.Teutoburg_Forest = fe_hb_sequence:new(
	"Teutoburg_Forest", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Teutoburg_Forest") end
);

fesequences_intro.Teutoburg_Forest:add_advice("Rom.HB.TF.Pre_01", "Rom.HB.TF.Pre_02", "Rom.HB.TF.Pre_03", "Rom.HB.TF.Pre_04");

fesequences_intro.Teutoburg_Forest:add_graphic("varus_portrait", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("arminius_portrait", "fade_in", 3000, "fade_out", 750);
fesequences_intro.Teutoburg_Forest:add_graphic("tf_battle", "fade_in", 750, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("map_panel", "desaturate", 3000, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_teutoburg_map", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("subs_panel", "fade_in", 500, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_romeland", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_cherusci_army1", "fade_in", 10000, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_army4", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_battle_teutoberg", "fade_in", 10000, "fade_out", 1000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip26", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip25", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip24", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip23", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip22", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip21", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip20", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip19", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip18", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip17", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip16", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip15", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip14", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip13", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip12", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip11", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip10", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip9", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Teutoburg_Forest:add_graphic("hb_rome_marchpip8", "fade_in", 300, "fade_out", 2000);


fesequences_intro.Teutoburg_Forest:play_graphic("map_panel", 1, 0, 2, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_teutoburg_map", 1, 1000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("subs_panel", 1, 100, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("varus_portrait", 1, 3000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("arminius_portrait", 3, 2000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("tf_battle", 1, 1000, 0, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_romeland", 1, 6000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip26", 1, 4000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip25", 1, 5000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip24", 1, 6000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip23", 1, 7000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip22", 1, 8000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip21", 1, 9000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip20", 1, 10000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip19", 1, 11000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip18", 1, 12000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip17", 1, 13000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip16", 1, 14000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip15", 1, 15000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip14", 1, 16000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip13", 1, 17000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip12", 1, 18000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip11", 1, 19000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip10", 1, 20000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip9", 1, 21000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_marchpip8", 1, 22000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_rome_army4", 1, 23000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_cherusci_army1", 1, 13000, 5, 0);
fesequences_intro.Teutoburg_Forest:play_graphic("hb_battle_teutoberg", 1, 13000, 5, 0);


fesequences_intro.Alesia = fe_hb_sequence:new(
	"Alesia", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Alesia") end
);

fesequences_intro.Alesia:add_advice("Rom.HB.AL.Pre_01", "Rom.HB.AL.Pre_02", "Rom.HB.AL.Pre_03", "Rom.HB.AL.Pre_04", "Rom.HB.AL.Pre_05");

fesequences_intro.Alesia:add_graphic("map_panel", "desaturate", 3000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("hb_alesia_map", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("subs_panel", "fade_in", 500, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("caesar_portrait_alesia", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("fourteenth_legion", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("hb_gaulland", "fade_in", 3000, "fade_out", 4000);
fesequences_intro.Alesia:add_graphic("hb_alesia", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("hb_battle_alesia", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("alesia_portrait", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("vercingetorix_portrait", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Alesia:add_graphic("hb_rome_army_alesia", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Alesia:add_graphic("hb_arverni_army1", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Alesia:add_graphic("hb_arverni_army2", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Alesia:add_graphic("hb_arverni_army3", "fade_in", 1000, "fade_out", 3000);


fesequences_intro.Alesia:play_graphic("map_panel", 1, 0, 2, 0);
fesequences_intro.Alesia:play_graphic("hb_alesia_map", 1, 1000, 6, 0);
fesequences_intro.Alesia:play_graphic("subs_panel", 1, 100, 6, 0);
fesequences_intro.Alesia:play_graphic("caesar_portrait_alesia", 1, 3000, 5, 7000);
fesequences_intro.Alesia:play_graphic("hb_gaulland", 1, 5000, 4, 0);
fesequences_intro.Alesia:play_graphic("hb_alesia", 4, 2000, 5, 7000);
fesequences_intro.Alesia:play_graphic("hb_battle_alesia", 4, 2000, 6, 0);
fesequences_intro.Alesia:play_graphic("fourteenth_legion", 2, 1000, 3, 0);
fesequences_intro.Alesia:play_graphic("alesia_portrait", 4, 2000, 5, 7000);
fesequences_intro.Alesia:play_graphic("vercingetorix_portrait", 3, 2000, 5, 7000);
fesequences_intro.Alesia:play_graphic("hb_rome_army_alesia", 4, 2000, 6, 0);
fesequences_intro.Alesia:play_graphic("hb_arverni_army1", 4, 2000, 6, 0);
fesequences_intro.Alesia:play_graphic("hb_arverni_army2", 5, 3000, 6, 0);
fesequences_intro.Alesia:play_graphic("hb_arverni_army3", 5, 4000, 6, 0);


fesequences_intro.Zama = fe_hb_sequence:new(
	"Zama", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Zama") end
);

fesequences_intro.Zama:add_advice("Rom.HB.ZA.Pre_01", "Rom.HB.ZA.Pre_02", "Rom.HB.ZA.Pre_03", "Rom.HB.ZA.Pre_04", "Rom.HB.ZA.Pre_05");

fesequences_intro.Zama:add_graphic("map_panel", "desaturate", 3000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("hb_zama_map", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("hb_zama_map_carthage", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("hb_zama_map_rome", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("subs_panel", "fade_in", 500, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("hannibal_portrait_zama", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("scipioafricanus_portrait", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("hb_zama", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("hb_battle_zama", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Zama:add_graphic("hb_rome_army_zama", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Zama:add_graphic("hb_carthage_army_zama", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Zama:add_graphic("hb_carthage_marchpip1", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Zama:add_graphic("hb_carthage_marchpip2", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Zama:add_graphic("hb_carthage_marchpip3", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Zama:add_graphic("hb_carthage_marchpip4", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Zama:add_graphic("hb_carthage_marchpip5", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Zama:add_graphic("hb_carthage_marchpip6", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Zama:add_graphic("hb_carthage_marchpip7", "fade_in", 300, "fade_out", 2000);


fesequences_intro.Zama:play_graphic("map_panel", 1, 0, 2, 0);
fesequences_intro.Zama:play_graphic("hb_zama_map", 1, 1000, 6, 0);
fesequences_intro.Zama:play_graphic("subs_panel", 1, 100, 6, 0);
fesequences_intro.Zama:play_graphic("hb_zama_map_rome", 1, 4000, 6, 0);
fesequences_intro.Zama:play_graphic("hb_zama_map_carthage", 1, 5000, 6, 0);
fesequences_intro.Zama:play_graphic("hannibal_portrait_zama", 2, 2500, 6, 0);
fesequences_intro.Zama:play_graphic("scipioafricanus_portrait", 2, 6000, 6, 0);
fesequences_intro.Zama:play_graphic("hb_rome_army_zama", 2, 7500, 6, 0);
fesequences_intro.Zama:play_graphic("hb_carthage_marchpip1", 3, 1000, 3, 8700);
fesequences_intro.Zama:play_graphic("hb_carthage_marchpip2", 3, 1700, 3, 8700);
fesequences_intro.Zama:play_graphic("hb_carthage_marchpip3", 3, 2400, 3, 8700);
fesequences_intro.Zama:play_graphic("hb_carthage_marchpip4", 3, 3100, 3, 8700);
fesequences_intro.Zama:play_graphic("hb_carthage_marchpip5", 3, 3800, 3, 8700);
fesequences_intro.Zama:play_graphic("hb_carthage_marchpip6", 3, 4500, 3, 8700);
fesequences_intro.Zama:play_graphic("hb_carthage_marchpip7", 3, 5200, 3, 8700);
fesequences_intro.Zama:play_graphic("hb_carthage_army_zama", 3, 5900, 6, 0);
fesequences_intro.Zama:play_graphic("hb_battle_zama", 4, 5200, 6, 0);
fesequences_intro.Zama:play_graphic("hb_zama", 5, 1000, 6, 0);


fesequences_intro.Cannae = fe_hb_sequence:new(
	"Cannae", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Cannae") end
);


fesequences_intro.Cannae:add_advice("Rom.HB.CN.Pre_01", "Rom.HB.CN.Pre_02", "Rom.HB.CN.Pre_03", "Rom.HB.CN.Pre_04", "Rom.HB.CN.Pre_05");

fesequences_intro.Cannae:add_graphic("map_panel", "desaturate", 3000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("hb_cannae_map", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("subs_panel", "fade_in", 500, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("hannibal_portrait_cannae", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("hb_battle_cannae1", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("hb_battle_cannae2", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_1", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_2", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_3", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_4", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_5", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_6", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_7", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_8", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_9", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("hb_carthage_marchpip2_10", "fade_in", 300, "fade_out", 2000);
fesequences_intro.Cannae:add_graphic("varro_portrait", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("cannae_army", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("hb_rome_army_cannae", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Cannae:add_graphic("hb_carthage_army_cannae", "fade_in", 1000, "fade_out", 3000);
fesequences_intro.Cannae:add_graphic("hb_battle_cannae3", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Cannae:add_graphic("hb_cannae", "fade_in", 1000, "fade_out", 1000);


fesequences_intro.Cannae:play_graphic("map_panel", 1, 0, 2, 0);
fesequences_intro.Cannae:play_graphic("hb_cannae_map", 1, 1000, 6, 0);
fesequences_intro.Cannae:play_graphic("subs_panel", 1, 100, 6, 0);
fesequences_intro.Cannae:play_graphic("hannibal_portrait_cannae", 2, 3000, 6, 0);
fesequences_intro.Cannae:play_graphic("hb_battle_cannae1", 2, 1000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_1", 2, 2000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_2", 2, 3000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_3", 2, 4000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_4", 2, 5000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_battle_cannae2", 2, 6000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_5", 2, 7000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_6", 2, 8000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_7", 2, 9000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_8", 2, 10000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_9", 2, 11000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_marchpip2_10", 2, 12000, 5, 1000);
fesequences_intro.Cannae:play_graphic("hb_carthage_army_cannae", 2, 13000, 6, 0);
fesequences_intro.Cannae:play_graphic("varro_portrait", 3, 4000, 6, 0);
fesequences_intro.Cannae:play_graphic("cannae_army", 4, 2500, 6, 0);
fesequences_intro.Cannae:play_graphic("hb_rome_army_cannae", 5, 800, 6, 0);
fesequences_intro.Cannae:play_graphic("hb_cannae", 5, 2000, 6, 0);
fesequences_intro.Cannae:play_graphic("hb_battle_cannae3", 5, 4000, 6, 0);













fesequences_intro.Pydna = fe_hb_sequence:new(
	"Pydna", 
	eh, 
	tm, 
	function() FrontEnd.start_historic_battle("Pydna") end
);


fesequences_intro.Pydna:add_advice("Rom.HB.PY.Pre_01", "Rom.HB.PY.Pre_02", "Rom.HB.PY.Pre_03", "Rom.HB.PY.Pre_04");
-- fesequences_intro.Pydna:add_advice("Rom.HB.CN.Pre_01", "Rom.HB.CN.Pre_02", "Rom.HB.CN.Pre_03", "Rom.HB.CN.Pre_04");

fesequences_intro.Pydna:add_graphic("map_panel", "desaturate", 3000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_map", "fade_in", 3000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("subs_panel", "fade_in", 500, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_cynoscephalae_label", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_cynoscephalae_marker", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_label", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_marker", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_pella_label", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_pella_marker", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_philip", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_perseus", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_romans", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_pip_01", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_pip_02", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_pip_03", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_pip_04", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_pip_05", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_marker", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_label", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_rome_mon", "fade_in", 1000, "fade_out", 1000);
fesequences_intro.Pydna:add_graphic("hb_pydna_macedon_mon", "fade_in", 1000, "fade_out", 1000);

fesequences_intro.Pydna:play_graphic("map_panel", 1, 0, 2, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_map", 1, 1000, 5, 0);
fesequences_intro.Pydna:play_graphic("subs_panel", 1, 100, 6, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_cynoscephalae_label", 1, 2500, 2, 1000);
fesequences_intro.Pydna:play_graphic("hb_pydna_cynoscephalae_marker", 1, 2000, 2, 1500);
fesequences_intro.Pydna:play_graphic("hb_pydna_pella_label", 1, 3500, 4, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_pella_marker", 1, 3000, 4, 500);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_label", 1, 3500, 4, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_marker", 1, 3000, 4, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_philip", 1, 2000, 2, 4000);
fesequences_intro.Pydna:play_graphic("hb_pydna_perseus", 2, 4000, 5, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_romans", 3, 4000, 5, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_pip_01", 4, 0, 4, 4750);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_pip_02", 4, 750, 4, 4750);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_pip_03", 4, 1500, 4, 4750);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_pip_04", 4, 2250, 4, 4750);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_pip_05", 4, 3000, 4, 4750);
fesequences_intro.Pydna:play_graphic("hb_pydna_rome_mon", 4, 3750, 5, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_macedon_mon", 4, 3750, 5, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_marker", 4, 3750, 5, 0);
fesequences_intro.Pydna:play_graphic("hb_pydna_label", 4, 4250, 5, 0);