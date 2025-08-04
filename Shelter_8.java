package model.buildings;

import java.util.Arrays;
import java.util.List;

import model.ECard;
import model.Player;
//#if(shelter)
public class Shelter extends Building {

	public Shelter() {
		super(EBuilding.SHELTER);
	}

	@Override
	public List<ECard> getResourceCosts() {
		//#if(scrap)
//@		return Arrays.asList(ECard.SCRAP, ECard.SCRAP, ECard.SCRAP, ECard.SCRAP, ECard.SCRAP);
		//#else
		return Arrays.asList(ECard.WOOD, ECard.WOOD, ECard.METAL, ECard.PLASTIC, ECard.PLASTIC);
		//#endif
	}
	
	@Override
	public void onBuild(Player p) {
		// grant 5 cards safe stash
	}

}
//#endif
