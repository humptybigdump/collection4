package brickcontroller.decorator;

import javafx.scene.layout.VBox;

public abstract class PopulationDecorator implements PopulationComponent {
	protected final PopulationComponent component;

	public PopulationDecorator(PopulationComponent component) {
		if (component == null)
			throw new IllegalArgumentException();
		this.component = component;
	}

	public abstract void populate(VBox root);
}
