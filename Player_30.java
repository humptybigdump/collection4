package model;

import model.buildings.*;

public class Player {

	public Building createBuilding(EBuilding building) {
		if (EBuilding.SHELTER.equals(building))
			return new Shelter();
		
		return original(building);
	}
	
}
