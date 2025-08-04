package model;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Random;
import java.util.Set;

import model.buildings.*;

public class Player {

	public static void main(String[] args) {
		Player player=new Player();
		
		for (int i=0;i<30;i++)
			player.drawCard();
		for (EBuilding t:EBuilding.values())
			if (player.build(t))
				System.out.println("Building "+t);

		//#if(sword)
//@		if (player.build(EBuilding.SWORD))
//@			System.out.println("Building "+EBuilding.SWORD);
		//#endif
	}
	
	private Random random = new Random();

	private Set<EBuilding> owns = new HashSet<>();
	private List<ECard> resources = new ArrayList<>();

	public Player() {
		super();
	}

	public Building createBuilding(EBuilding building) {
		switch (building) {
		//#if(axe)
		case AXE:
			return new Axe();
		//#endif
		//#if(club)
//@		case CLUB:
//@			return new Club();
		//#endif
		//#if(sword)
//@		case SWORD:
//@			return new Sword();
		//#endif
		//#if(fire)
//@		case FIREPLACE:
//@			return new FirePlace();
		//#endif
		//#if(shelter)
		case SHELTER:
			return new Shelter();
		//#endif
		default:
			return null;
		}
	}

	public boolean drawCard() {
		ECard[] cards = ECard.values();
		ECard card = cards[random.nextInt(cards.length)];
		return resources.add(card);
	}

	public boolean build(EBuilding t) {
		Building b = createBuilding(t);
		if (b == null)
			return false;
		List<ECard> costs = b.getResourceCosts();
		if (b.canBuild(owns) && canUseResources(costs)) {
			useResources(costs);
			owns.add(t);
			b.onBuild(this);
			return true;
		}
		return false;
	}

	private void useResources(List<ECard> costs) {
		if (canUseResources(costs))
			for (ECard c : costs)
				resources.remove(c);
	}

	private boolean canUseResources(List<ECard> costs) {
		if (costs == null)
			return false;
		List<ECard> current = new ArrayList<>();
		current.addAll(resources);
		for (ECard c : costs)
			if (!current.remove(c))
				return false;
		return true;
	}

}
