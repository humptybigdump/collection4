package model; 

import java.util.ArrayList; 
import java.util.List; 
import java.util.Random; 

import model.buildings.*; 
import java.util.HashSet; 
import java.util.Set; 

public   class  Player {
	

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

	

	public static void main(String[] args) {
		Player player = new Player();

		for (int i = 0; i < 30; i++)
			player.drawCard();
		for (EBuilding t : EBuilding.values())
			if (player.build(t))
				System.out.println("Building " + t);

		//This only works if the sword feature is selected
		//if (player.build(EBuilding.SWORD))
		//	System.out.println("Building " + EBuilding.SWORD);

	}

	

	private Set<EBuilding> owns = new HashSet<EBuilding>();

	
	private List<ECard> resources = new ArrayList<ECard>();

	

	public Player() {
		super();
	}

	

	 private Building  createBuilding__wrappee__build  (EBuilding building) {
		return null;
	}

	

	 private Building  createBuilding__wrappee__shelter  (EBuilding building) {
		if (EBuilding.SHELTER.equals(building))
			return new Shelter();
		
		return createBuilding__wrappee__build(building);
	}

	

	public Building createBuilding(EBuilding building) {
		if (EBuilding.CLUB.equals(building))
			return new Club();
		
		return createBuilding__wrappee__shelter(building);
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


}
