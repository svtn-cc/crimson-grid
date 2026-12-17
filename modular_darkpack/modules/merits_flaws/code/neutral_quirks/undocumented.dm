
/datum/quirk/darkpack/undocumented
	name = "Undocumented"
	desc = "Так уж вышло, что действительных документов у вас нет. Полиции это может не понравиться."
	ttrpg_sources = list(/datum/source_book/homebrew = WE_MADE_IT_UP)
	value = 0
	quirk_flags = QUIRK_HUMAN_ONLY|QUIRK_HIDE_FROM_SCAN
	icon = FA_ICON_FILE_CIRCLE_QUESTION
	mob_trait = TRAIT_UNDOCUMENTED
	gain_text = span_warning("У вас нет документов.")
	lose_text = span_notice("Документы снова при вас.")
	failure_message = "Надо же, документы всё это время лежали тут!"

/datum/quirk/darkpack/undocumented/add()
	. = ..()
	var/mob/living/carbon/human/undocumented = astype(quirk_holder)
	if(!undocumented)
		return

	for(var/item in undocumented.gather_belongings()) // prolly a faster way to do this
		if(istype(item, /obj/item/identification))
			qdel(item)
