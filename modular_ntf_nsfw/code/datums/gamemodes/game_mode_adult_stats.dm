// Restore the adult round-end statistics and the adult xeno pregnancy limit.

/datum/game_mode/pre_setup()
	. = ..()
	if(.)
		GLOB.max_larva_count_per_mob = max_larva_preg_at_once ? max_larva_preg_at_once : MAX_LARVA_PREGNANCIES_DEFAULT
	return .

/datum/game_mode/announce_round_stats()
	var/list/parts = list({"[span_round_body("The end of round statistics are:")]<br>
		<br>There were [GLOB.round_statistics.total_projectiles_fired[FACTION_TERRAGOV]] total projectiles fired.
		<br>[GLOB.round_statistics.total_projectile_hits[FACTION_TERRAGOV] ? GLOB.round_statistics.total_projectile_hits[FACTION_TERRAGOV] : "No"] projectiles managed to hit marines. For a [(GLOB.round_statistics.total_projectile_hits[FACTION_TERRAGOV] / max(GLOB.round_statistics.total_projectiles_fired[FACTION_TERRAGOV], 1)) * 100]% friendly fire rate!"})
	if(GLOB.round_statistics.total_projectile_hits[FACTION_XENO_NORMAL])
		parts += "[GLOB.round_statistics.total_projectile_hits[FACTION_XENO_NORMAL]] projectiles managed to hit xenomorphs. For a [(GLOB.round_statistics.total_projectile_hits[FACTION_XENO_NORMAL] / max(GLOB.round_statistics.total_projectiles_fired[FACTION_TERRAGOV], 1)) * 100]% accuracy total!"

	if(GLOB.round_statistics.intel_max_chain)
		parts += "The longest intel chain cashed in had length [GLOB.round_statistics.intel_max_chain]."
	for(var/chain_length in GLOB.round_statistics.intel_chain_sold_by_list)
		parts += "The first chain of length [chain_length] cashed in was cashed in by [GLOB.round_statistics.intel_chain_sold_by_list[chain_length]] for [GLOB.round_statistics.intel_chain_sold_for_list[chain_length]]."
	for(var/sheet_name in GLOB.round_statistics.portable_stats_by_sheet_name)
		parts += "Groundside generators produced [DisplayEnergy(GLOB.round_statistics.portable_stats_by_sheet_name[sheet_name]["power output"])] of electricty from [GLOB.round_statistics.portable_stats_by_sheet_name[sheet_name]["fuel used"]] sheets of [sheet_name] fuel."
	parts += "Groundside Area Power Controllers were charged by a total of [DisplayEnergy(GLOB.round_statistics.apc_input_ground)] and outputted a total of [DisplayEnergy(GLOB.round_statistics.apc_output_ground)] of electricity."
	parts += "Groundside SMESes were charged by a total of [DisplayEnergy(GLOB.round_statistics.smes_input_ground)] and outputted a total of [DisplayEnergy(GLOB.round_statistics.smes_output_ground)] of electricity."
	parts += "Groundside geothermals produced [DisplayEnergy(GLOB.round_statistics.geothermal_output_ground)] of electricity."
	if(GLOB.round_statistics.strategic_psypoints_from_generators)
		parts += "[GLOB.round_statistics.strategic_psypoints_from_generators] strategic psy points were obtained from geothermals, at an average rate of [GLOB.round_statistics.strategic_psypoints_from_generators * ((1 HOURS) /(1 SECONDS)) / GLOB.round_statistics.generator_seconds] points per geothermal per hour."
		var/avg_gen_time = GLOB.round_statistics.generator_seconds * 1 SECONDS / GLOB.generators_on_ground
		parts += "The average geothermal was held by xenos for [DisplayTimeText(avg_gen_time)], or [100 * avg_gen_time / GLOB.round_statistics.groundside_time_total]% of the round."
	if(GLOB.round_statistics.strategic_psypoints_from_hive_target_rewards)
		parts += "[GLOB.round_statistics.strategic_psypoints_from_hive_target_rewards] strategic psy points were obtained from [GLOB.round_statistics.hive_target_rewards] hive target rewards, for an average of [GLOB.round_statistics.strategic_psypoints_from_hive_target_rewards/GLOB.round_statistics.hive_target_rewards] points per hive target reward claimed."
	if(GLOB.round_statistics.total_embryos_rewarding)
		parts += "[GLOB.round_statistics.strategic_psypoints_from_embryos] strategic psy points were obtained from [GLOB.round_statistics.total_embryos_rewarding] embryos, for an average of [GLOB.round_statistics.strategic_psypoints_from_embryos/GLOB.round_statistics.total_embryos_rewarding] points per embryo."
	if(GLOB.round_statistics.total_larva_burst)
		parts += "[GLOB.round_statistics.strategic_psypoints_from_births] strategic psy points were obtained from [GLOB.round_statistics.total_larva_burst] larva births, for an average of [GLOB.round_statistics.strategic_psypoints_from_births/GLOB.round_statistics.total_larva_burst] points per larva born."
	if(GLOB.round_statistics.strategic_psypoints_from_cocoons)
		parts += "[GLOB.round_statistics.strategic_psypoints_from_cocoons] strategic psy points were obtained from [GLOB.round_statistics.cocoons] cocoons, for an average of [GLOB.round_statistics.strategic_psypoints_from_cocoons/GLOB.round_statistics.cocoons] points per cocoon."
	if(GLOB.round_statistics.strategic_psypoints_from_psydrains)
		parts += "[GLOB.round_statistics.strategic_psypoints_from_psydrains] strategic psy points were obtained from [GLOB.round_statistics.psydrains] psydrains, for an average of [GLOB.round_statistics.strategic_psypoints_from_psydrains/GLOB.round_statistics.psydrains] points per psydrain."
	if(GLOB.round_statistics.strategic_psypoints_from_intel)
		parts += "[GLOB.round_statistics.strategic_psypoints_from_intel] strategic psy points were obtained from intel disks."
	if(GLOB.round_statistics.biomass_from_hive_target_rewards)
		parts += "[GLOB.round_statistics.biomass_from_hive_target_rewards] biomass was obtained from [GLOB.round_statistics.hive_target_rewards] hive target rewards, for an average of [GLOB.round_statistics.biomass_from_hive_target_rewards/GLOB.round_statistics.hive_target_rewards] points per hive target reward claimed."
	if(GLOB.round_statistics.total_embryos_rewarding)
		parts += "[GLOB.round_statistics.biomass_from_embryos] biomass was obtained from [GLOB.round_statistics.total_embryos_rewarding] embryos, for an average of [GLOB.round_statistics.biomass_from_embryos/GLOB.round_statistics.total_embryos_rewarding] points per embryo."
	if(GLOB.round_statistics.total_larva_burst)
		parts += "[GLOB.round_statistics.biomass_from_births] biomass was obtained from [GLOB.round_statistics.total_larva_burst] larva births, for an average of [GLOB.round_statistics.biomass_from_births/GLOB.round_statistics.total_larva_burst] points per larva born."
	if(GLOB.round_statistics.biomass_from_cocoons)
		parts += "[GLOB.round_statistics.biomass_from_cocoons] biomass was obtained from [GLOB.round_statistics.cocoons] cocoons, for an average of [GLOB.round_statistics.biomass_from_cocoons/GLOB.round_statistics.cocoons] points per cocoon."
	if(GLOB.round_statistics.biomass_from_psydrains)
		parts += "[GLOB.round_statistics.biomass_from_psydrains] biomass was obtained from [GLOB.round_statistics.psydrains] psydrains, for an average of [GLOB.round_statistics.biomass_from_psydrains/GLOB.round_statistics.psydrains] points per psydrain."
	if(GLOB.round_statistics.monkey_orgasms)
		parts += "[GLOB.round_statistics.monkey_orgasms] orgasms were experienced by monkies"
	if(GLOB.round_statistics.human_orgasms)
		parts += "[GLOB.round_statistics.human_orgasms] orgasms were experienced by humans"
	if(GLOB.round_statistics.xeno_orgasms)
		parts += "[GLOB.round_statistics.xeno_orgasms] orgasms were experienced by xenos"

	if(GLOB.round_statistics.grenades_thrown)
		parts += "[GLOB.round_statistics.grenades_thrown] total grenades exploded."
	else
		parts += "No grenades exploded."
	if(GLOB.round_statistics.mortar_shells_fired)
		parts += "[GLOB.round_statistics.mortar_shells_fired] mortar shells were fired."
	if(GLOB.round_statistics.howitzer_shells_fired)
		parts += "[GLOB.round_statistics.howitzer_shells_fired] howitzer shells were fired."
	if(GLOB.round_statistics.rocket_shells_fired)
		parts += "[GLOB.round_statistics.rocket_shells_fired] rocket artillery shells were fired."
	if(GLOB.round_statistics.obs_fired)
		parts += "[GLOB.round_statistics.obs_fired] orbital bombardements were fired."
	if(GLOB.round_statistics.total_human_deaths[FACTION_TERRAGOV])
		parts += "[GLOB.round_statistics.total_human_deaths[FACTION_TERRAGOV]] people were killed, among which [GLOB.round_statistics.total_human_revives[FACTION_TERRAGOV]] were revived and [GLOB.round_statistics.total_human_respawns] respawned. For a [(GLOB.round_statistics.total_human_revives[FACTION_TERRAGOV] / max(GLOB.round_statistics.total_human_deaths[FACTION_TERRAGOV], 1)) * 100]% revival rate and a [(GLOB.round_statistics.total_human_respawns / max(GLOB.round_statistics.total_human_deaths[FACTION_TERRAGOV], 1)) * 100]% respawn rate."
	if(GLOB.round_statistics.zombies_permad)
		parts += "[GLOB.round_statistics.zombies_permad] zombies were permanently killed."
	if(SSevacuation.human_escaped)
		parts += "[SSevacuation.human_escaped] marines manage to evacuate, among [SSevacuation.initial_human_on_ship] that were on ship when xenomorphs arrived."
	if(GLOB.round_statistics.now_pregnant)
		parts += "[GLOB.round_statistics.now_pregnant] people infected among which [GLOB.round_statistics.total_larva_burst] burst. For a [(GLOB.round_statistics.total_larva_burst / max(GLOB.round_statistics.now_pregnant, 1)) * 100]% successful delivery rate!"
	if(length(GLOB.round_statistics.workout_counts))
		for(var/faction in GLOB.round_statistics.workout_counts)
			parts += "The [faction] faction did [GLOB.round_statistics.workout_counts[faction]] workout sets."
	if(GLOB.round_statistics.queen_screech)
		parts += "[GLOB.round_statistics.queen_screech] Queen screeches."
	if(GLOB.round_statistics.warrior_lunges)
		parts += "[GLOB.round_statistics.warrior_lunges] Warriors lunges."
	if(GLOB.round_statistics.crusher_stomp_victims)
		parts += "[GLOB.round_statistics.crusher_stomp_victims] people stomped by Crushers."
	if(GLOB.round_statistics.praetorian_spray_direct_hits)
		parts += "[GLOB.round_statistics.praetorian_spray_direct_hits] people hit directly by a Praetorian acid spray."
	if(GLOB.round_statistics.behemoth_rock_victims)
		parts += "[GLOB.round_statistics.behemoth_rock_victims] people hit directly by a Behemoth boulder."
	if(GLOB.round_statistics.weeds_planted)
		parts += "[GLOB.round_statistics.weeds_planted] weed nodes planted."
	if(GLOB.round_statistics.weeds_destroyed)
		parts += "[GLOB.round_statistics.weeds_destroyed] weed tiles removed."
	if(GLOB.round_statistics.all_acid_applied)
		parts += "[GLOB.round_statistics.all_acid_applied] objects vomitted on with corrosive acid."
	if(GLOB.round_statistics.trap_holes)
		parts += "[GLOB.round_statistics.trap_holes] holes for acid and huggers were made."
	if(GLOB.round_statistics.drone_acidic_salve)
		parts += "[GLOB.round_statistics.drone_acidic_salve] health points restored through Drone's Acidic Salve."
	if(GLOB.round_statistics.drone_acidic_salve_sunder)
		parts += "[GLOB.round_statistics.drone_acidic_salve_sunder] sunder removed through Drone's Acidic Salve."
	if(GLOB.round_statistics.drone_essence_link)
		parts += "[GLOB.round_statistics.drone_essence_link] health points restored through Drone's Essence Link."
	if(GLOB.round_statistics.drone_essence_link_sunder)
		parts += "[GLOB.round_statistics.drone_essence_link_sunder] sunder removed through Drone's Essence Link."
	if(GLOB.round_statistics.hivelord_healing_infusion)
		parts += "[GLOB.round_statistics.hivelord_healing_infusion] health points restored through Hivelord's Healing Infusion."
	if(GLOB.round_statistics.hivelord_healing_infusion_sunder)
		parts += "[GLOB.round_statistics.hivelord_healing_infusion_sunder] sunder removed through Hivelord's Healing Infusion."
	if(GLOB.round_statistics.sentinel_drain_stings)
		parts += "[GLOB.round_statistics.sentinel_drain_stings] number of times Sentinel drain sting was used."
	if(GLOB.round_statistics.defender_charge_victims)
		parts += "[GLOB.round_statistics.defender_charge_victims] number of times people were charged down by Defenders."
	if(GLOB.round_statistics.defender_tail_sweeps)
		parts += "[GLOB.round_statistics.defender_tail_sweeps] number of times people were tail swept by Defenders, knocking down [GLOB.round_statistics.defender_tail_sweep_hits] people."
	if(GLOB.round_statistics.runner_pounce_victims)
		parts += "[GLOB.round_statistics.runner_pounce_victims] number of times Runners and Hunters pounced on people, out of which [GLOB.round_statistics.runner_savage_attacks] were savage attacks."
	if(GLOB.round_statistics.runner_evasions)
		parts += "[GLOB.round_statistics.runner_evasions] number of times Runners began to evade."
	if(GLOB.round_statistics.runner_items_stolen)
		parts += "[GLOB.round_statistics.runner_items_stolen] items stolen by Runners."
	if(GLOB.round_statistics.melter_acid_shrouds)
		parts += "[GLOB.round_statistics.melter_acid_shrouds] number of times Melters created an acid shroud."
	if(GLOB.round_statistics.melter_acidic_missiles)
		parts += "[GLOB.round_statistics.melter_acidic_missiles] number of times Melters became an acidic missile."
	if(GLOB.round_statistics.psychic_flings)
		parts += "[GLOB.round_statistics.psychic_flings] number of times Shrikes used psychic fling."
	if(GLOB.round_statistics.psychic_cures)
		parts += "[GLOB.round_statistics.psychic_cures] number of times Shrikes healed a Xenomorph with psychic cure."
	if(GLOB.round_statistics.sentinel_neurotoxin_stings)
		parts += "[GLOB.round_statistics.sentinel_neurotoxin_stings] number of times neurotoxin sting was used."
	if(GLOB.round_statistics.pyrogen_fireballs)
		parts += "[GLOB.round_statistics.pyrogen_fireballs] number of times Pyrogens conjured a fireball."
	if(GLOB.round_statistics.pyrogen_infernos)
		parts += "[GLOB.round_statistics.pyrogen_infernos] number of times Pyrogens erupted into an inferno."
	if(GLOB.round_statistics.pyrogen_firestorms)
		parts += "[GLOB.round_statistics.pyrogen_firestorms] number of times Pyrogens conjured a firestorm."
	if(GLOB.round_statistics.ozelomelyn_stings)
		parts += "[GLOB.round_statistics.ozelomelyn_stings] number of times ozelomelyn sting was used."
	if(GLOB.round_statistics.defiler_defiler_stings)
		parts += "[GLOB.round_statistics.defiler_defiler_stings] number of times Defilers stung."
	if(GLOB.round_statistics.defiler_neurogas_uses)
		parts += "[GLOB.round_statistics.defiler_neurogas_uses] number of times Defilers vented neurogas."
	if(GLOB.round_statistics.defiler_reagent_slashes)
		parts += "[GLOB.round_statistics.defiler_reagent_slashes] number of times Defilers struck an enemy with their reagent slash."
	if(GLOB.round_statistics.xeno_unarmed_attacks && GLOB.round_statistics.xeno_bump_attacks)
		parts += "[GLOB.round_statistics.xeno_bump_attacks] bump attacks, which made up [(GLOB.round_statistics.xeno_bump_attacks / GLOB.round_statistics.xeno_unarmed_attacks) * 100]% of all attacks ([GLOB.round_statistics.xeno_unarmed_attacks])."
	if(GLOB.round_statistics.xeno_rally_hive)
		parts += "[GLOB.round_statistics.xeno_rally_hive] number of times xeno leaders rallied the hive."
	if(GLOB.round_statistics.hivelord_healing_infusions)
		parts += "[GLOB.round_statistics.hivelord_healing_infusions] number of times Hivelords used healing infusion."
	if(GLOB.round_statistics.spitter_acid_sprays)
		parts += "[GLOB.round_statistics.spitter_acid_sprays] number of times Spitters spewed an acid spray."
	if(GLOB.round_statistics.spitter_scatter_spits)
		parts += "[GLOB.round_statistics.spitter_scatter_spits] number of times Spitters horked up scatter spits."
	if(GLOB.round_statistics.globadier_grenades_thrown)
		parts += "[GLOB.round_statistics.globadier_grenades_thrown] number of times grenades were thrown by Globadiers."
	if(GLOB.round_statistics.globadier_mines_placed)
		parts += "[GLOB.round_statistics.globadier_mines_placed] number of times Globadiers placed a mine."
	if(GLOB.round_statistics.globadier_XADAR_fired)
		parts += "[GLOB.round_statistics.globadier_XADAR_fired] number of times Globadiers fired an acid rocket."
	if(GLOB.round_statistics.ravager_endures)
		parts += "[GLOB.round_statistics.ravager_endures] number of times Ravagers used endure."
	if(GLOB.round_statistics.bull_crush_hit)
		parts += "[GLOB.round_statistics.bull_crush_hit] number of times Bulls crushed marines."
	if(GLOB.round_statistics.bull_gore_hit)
		parts += "[GLOB.round_statistics.bull_gore_hit] number of times Bulls gored marines."
	if(GLOB.round_statistics.bull_headbutt_hit)
		parts += "[GLOB.round_statistics.bull_headbutt_hit] number of times Bulls headbutted marines."
	if(GLOB.round_statistics.hunter_silence_targets)
		parts += "[GLOB.round_statistics.hunter_silence_targets] number of targets silenced by Hunters."
	if(GLOB.round_statistics.hunter_marks)
		parts += "[GLOB.round_statistics.hunter_marks] number of times Hunters marked a target for death."
	if(GLOB.round_statistics.hunter_cloaks)
		parts += "[GLOB.round_statistics.hunter_cloaks] number of times Hunters cloaked themselves in darkness, resulting in [GLOB.round_statistics.hunter_cloak_victims] successful stealth attacks."
	if(GLOB.round_statistics.ravager_rages)
		parts += "[GLOB.round_statistics.ravager_rages] number of times Ravagers raged."
	if(GLOB.round_statistics.boiler_acid_smokes)
		parts += "[GLOB.round_statistics.boiler_acid_smokes] number of times Boilers spat out a glob of acid."
	if(GLOB.round_statistics.boiler_neuro_smokes)
		parts += "[GLOB.round_statistics.boiler_neuro_smokes] number of times Boilers spat out a glob of neurotoxin."
	if(GLOB.round_statistics.boiler_aphro_smokes)
		parts += "[GLOB.round_statistics.boiler_aphro_smokes] number of times Boilers spat out a glob of aphrotoxin."
	if(GLOB.round_statistics.psy_crushes)
		parts += "[GLOB.round_statistics.psy_crushes] number of times Warlocks used psychic crush."
	if(GLOB.round_statistics.psy_blasts)
		parts += "[GLOB.round_statistics.psy_blasts] number of times Warlocks used psychic blast."
	if(GLOB.round_statistics.psy_lances)
		parts += "[GLOB.round_statistics.psy_lances] number of times Warlocks used psychic lance."
	if(GLOB.round_statistics.psy_shields)
		parts += "[GLOB.round_statistics.psy_shields] number of times Warlocks used psychic shield."
	if(GLOB.round_statistics.psy_shield_blasts)
		parts += "[GLOB.round_statistics.psy_shield_blasts] number of times Warlocks detonated a psychic shield."
	if(GLOB.round_statistics.transfusion_overheal)
		parts += "[GLOB.round_statistics.transfusion_overheal] points of overhealing were given by Gorgers through Transfusion."
	if(GLOB.round_statistics.larva_from_psydrain)
		parts += "[GLOB.round_statistics.larva_from_psydrain] larvas came from psydrain."
	if(GLOB.round_statistics.larva_from_silo)
		parts += "[GLOB.round_statistics.larva_from_silo] larvas came from silos."
	if(GLOB.round_statistics.larva_from_cocoon)
		parts += "[GLOB.round_statistics.larva_from_cocoon] larvas came from cocoons."
	if(GLOB.round_statistics.larva_from_marine_spawning)
		parts += "[GLOB.round_statistics.larva_from_marine_spawning] larvas came from marines spawning."
	if(GLOB.round_statistics.larva_debt_from_marines_cryoing)
		parts += "[GLOB.round_statistics.larva_debt_from_marines_cryoing] larva debt came from marines cryoing."
	if(GLOB.round_statistics.larva_from_siloing_body)
		parts += "[GLOB.round_statistics.larva_from_siloing_body] larvas came from siloing bodies."
	if(GLOB.round_statistics.larva_from_intel)
		parts += "[GLOB.round_statistics.larva_from_intel] larvas came from intel disk rewards."
	if(GLOB.round_statistics.larva_from_converted_psypoints)
		parts += "[GLOB.round_statistics.larva_from_converted_psypoints] larvas came from converted psy points."
	if(GLOB.round_statistics.larva_from_converted_biomass)
		parts += "[GLOB.round_statistics.larva_from_converted_biomass] larvas came from converted biomass."
	if(GLOB.round_statistics.larva_from_hive_target_rewards)
		parts += "[GLOB.round_statistics.larva_from_hive_target_rewards] larvas came from hive target rewards."
	if(GLOB.round_statistics.larva_from_crash_autobalance)
		parts += "[GLOB.round_statistics.larva_from_crash_autobalance] larvas were added automatically due to low xeno pop on crash."
	if(GLOB.round_statistics.points_from_ambrosia)
		parts += "[GLOB.round_statistics.points_from_ambrosia] requisitions points gained from ambrosia."
	if(GLOB.round_statistics.points_from_intel)
		parts += "[GLOB.round_statistics.points_from_intel] requisitions points gained from intel."
	if(GLOB.round_statistics.points_from_objectives)
		parts += "[GLOB.round_statistics.points_from_objectives] requisitions points gained from objectives."
	if(GLOB.round_statistics.points_from_mining)
		parts += "[GLOB.round_statistics.points_from_mining] requisitions points gained from mining."
	if(GLOB.round_statistics.points_from_research)
		parts += "[GLOB.round_statistics.points_from_research] requisitions points gained from research."
	if(GLOB.round_statistics.points_from_xenos)
		parts += "[GLOB.round_statistics.points_from_xenos] requisitions points gained from xenomorph sales."
	if(GLOB.round_statistics.acid_maw_fires)
		parts += "[GLOB.round_statistics.acid_maw_fires] Acid Maw uses."
	if(GLOB.round_statistics.acid_jaw_fires)
		parts += "[GLOB.round_statistics.acid_jaw_fires] Acid Jaw uses."
	if(GLOB.round_statistics.sandevistan_uses)
		var/sandevistan_text = "[GLOB.round_statistics.sandevistan_uses] number of times someone was boosted by a ChronOS implant"
		if(GLOB.round_statistics.sandevistan_gibs)
			sandevistan_text += ", of which [GLOB.round_statistics.sandevistan_gibs] resulted in a gib!"
		else
			sandevistan_text += ", and nobody was gibbed by it!"
		parts += sandevistan_text

	if(length(GLOB.round_statistics.req_items_produced))
		parts += ""  // make it special from other stats above
		parts += "Requisitions produced: "
		for(var/atom/movable/path AS in GLOB.round_statistics.req_items_produced)
			var/last = GLOB.round_statistics.req_items_produced[length(GLOB.round_statistics.req_items_produced)]
			parts += "[GLOB.round_statistics.req_items_produced[path]] [initial(path.name)][last ? "." : ","]"

	status_update_round_end(parts)
	if(length(parts))
		return "<div class='panel stationborder'>[parts.Join("<br>")]</div>"
	else
		return ""
