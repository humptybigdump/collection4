package model;

import java.util.ArrayList;
import java.util.List;
import java.util.Random;

import model.buildings.*;

public class Player {

	private Random random = new Random();

	public boolean drawCard() {
		ECard[] cards = ECard.values();
		ECard card = cards[random.nextInt(cards.length)];
		return resources.add(card);
	}
	
	private boolean canUseResources(List<ECard> costs) {
		if (costs == null)
			return false;
		List<ECard> current = new ArrayList<ECard>();
		current.addAll(resources);
		for (ECard c : costs)
			if (!current.remove(c))
				return false;
		return true;
	}	
	
}
