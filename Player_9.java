package model;

import model.buildings.*;

public class Player {

	public Building createBuilding(EBuilding building) {
		if (EBuilding.CLUB.equals(building))
			return new Club();
		
		return original(building);
	}
	
}
