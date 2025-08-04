package model.buildings; 

import java.util.Arrays; 
import java.util.List; 

import model.ECard; 
import model.Player; 

public  class  Shelter  extends Building {
	

	public Shelter() {
		super(EBuilding.SHELTER);
	}

	

	@Override
	public List<ECard> getResourceCosts() {
		return Arrays.asList(ECard.WOOD, ECard.WOOD, ECard.METAL, ECard.PLASTIC, ECard.PLASTIC);
	}

	
	
	@Override
	public void onBuild(Player p) {
		// grant 5 cards safe stash
	}


}
