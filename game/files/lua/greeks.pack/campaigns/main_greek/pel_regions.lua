-------------------------------------------------------
-------------------------------------------------------
--	SAVEGAME
-------------------------------------------------------
-------------------------------------------------------

cm:register_saving_game_callback(
	function(context)
		for i,value in pairs(region_excerpts_played) do
			cm:save_value("region_excerpts_played_"..i, value, context)
		end
	end
);

cm:register_loading_game_callback(
	function(context)
		output("register_loading_game_callback() called");
		for i,value in pairs(region_excerpts_played) do
			region_excerpts_played[i] = cm:load_value("region_excerpts_played_"..i, 0, context)
		end
	end
);

-------------------------------------------------------
-------------------------------------------------------
--	VALUES
-------------------------------------------------------
-------------------------------------------------------

function print_region_excerpts_played()
	output("region_excerpts_played values:");
	inc_tab();
	for i, value in pairs(region_excerpts_played) do
		output(tostring(i) .. ": " .. tostring(value));
	end;
	dec_tab();
	output("");
end;

region_excerpts_played = {
["pel_aigian_khios"] = 0,
["pel_aigian_mytilene"] = 0,
["pel_aigian_oinoi"] = 0,
["pel_aigian_samos"] = 0,
["pel_aitolia_naupaktos"] = 0,
["pel_aitolia_thermon"] = 0,
["pel_ambrakia_ambrakia"] = 0,
["pel_ambrakia_anaktorio"] = 0,
["pel_ambrakia_pronnoi"] = 0,
["pel_amphipolis_amphipolis"] = 0,
["pel_amphipolis_krinides"] = 0,
["pel_argolis_argos"] = 0,
["pel_argolis_korinthos"] = 0,
["pel_argolis_mantinea"] = 0,
["pel_argolis_melos"] = 0,
["pel_attike_athenai"] = 0,
["pel_attike_laviro"] = 0,
["pel_attike_naxos"] = 0,
["pel_attike_paros"] = 0,
["pel_boiotia_delphi"] = 0,
["pel_boiotia_lamia"] = 0,
["pel_boiotia_opos"] = 0,
["pel_boiotia_thebai"] = 0,
["pel_dodekanisa_karpathos"] = 0,
["pel_dodekanisa_kos"] = 0,
["pel_dodekanisa_lindos"] = 0,
["pel_dodekanisa_rodos"] = 0,
["pel_elis_elis"] = 0,
["pel_elis_olympia"] = 0,
["pel_elis_patrai"] = 0,
["pel_elis_zakynthos"] = 0,
["pel_epeiros_antigonia"] = 0,
["pel_epeiros_dodona"] = 0,
["pel_epeiros_elaea"] = 0,
["pel_epeiros_korkyra"] = 0,
["pel_euboia_andros"] = 0,
["pel_euboia_kalkis"] = 0,
["pel_euboia_karystos"] = 0,
["pel_euboia_oreos"] = 0,
["pel_hellespontos_byzantion"] = 0,
["pel_hellespontos_kypsela"] = 0,
["pel_hellespontos_perinthos"] = 0,
["pel_hellespontos_sestos"] = 0,
["pel_ionia_ephesos"] = 0,
["pel_ionia_halikarnassos"] = 0,
["pel_ionia_knidos"] = 0,
["pel_ionia_miletos"] = 0,
["pel_kalkidike_mende"] = 0,
["pel_kalkidike_olinthos"] = 0,
["pel_kalkidike_torone"] = 0,
["pel_karia_kibyra"] = 0,
["pel_karia_kolossai"] = 0,
["pel_karia_phaselis"] = 0,
["pel_karia_xanthos"] = 0,
["pel_krete_gortyna"] = 0,
["pel_krete_knossos"] = 0,
["pel_krete_kydonia"] = 0,
["pel_lakedaimon_kythera"] = 0,
["pel_lakedaimon_messenia"] = 0,
["pel_lakedaimon_pylos"] = 0,
["pel_lakedaimon_sparta"] = 0,
["pel_lydia_sardeis"] = 0,
["pel_lydia_smyrna"] = 0,
["pel_makedon_aigai"] = 0,
["pel_makedon_argos_orestiko"] = 0,
["pel_makedon_arnisa"] = 0,
["pel_makedon_dion"] = 0,
["pel_mysia_ilion"] = 0,
["pel_mysia_kyzikos"] = 0,
["pel_mysia_myrina"] = 0,
["pel_mysia_pergamon"] = 0,
["pel_thessaly_larisa"] = 0,
["pel_thessaly_pharsalos"] = 0,
["pel_thessaly_pherae"] = 0,
["pel_thraike_abdera"] = 0,
["pel_thraike_ainos"] = 0,
["pel_thraike_maroneia"] = 0,
["pel_thraike_thasos"] = 0,
}

-- EXCERPTS SCRIPTING

local function OnSettlementSelected(context)
	if not CampaignUI.IsMultiplayer() then
		local region_name = context:garrison_residence():region():name();
		
		
		for i,v in pairs(region_excerpts_played) do
			if i==region_name then
				if v == 0 then 
					region_excerpts_played[i] = 1
					show_advice("pel_region_"..region_name);
					add_infotext(1, "pel_region_"..region_name.."_info");
				end
			end
        end
	end
end

cm:add_listener(
	"advice_on_settlement_selected",
	"SettlementSelected",
	true,
	function(context) OnSettlementSelected(context) end,
	true
);