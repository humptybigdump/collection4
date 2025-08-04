package model;

import java.util.ArrayList;
import java.util.List;

import model.buildings.*;

public class Player {

	public boolean drawCard() {
		return resources.add(ECard.SCRAP);
	}
	
	private boolean canUseResources(List<ECard> costs) {
		return costs!=null && costs.size()<=resources.size();
	}
	
	
}
