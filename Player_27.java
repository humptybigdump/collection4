package model;

import model.buildings.*;

public class Player {

	public Building createBuilding(EBuilding building) {
		if (EBuilding.FIREPLACE.equals(building))
			return new FirePlace();
		
		return original(building);
	}
	
}
