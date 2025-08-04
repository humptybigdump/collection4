package model;

import model.buildings.*;

public class Player {

	public Building createBuilding(EBuilding building) {
		if (EBuilding.SWORD.equals(building))
			return new Sword();
		
		return original(building);
	}
	
}
